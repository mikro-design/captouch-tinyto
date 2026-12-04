#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
"""ngspice sweeps for the captouch sigma-delta modulator.

  python3 sweep.py NETLIST transfer   density vs. electrode C, gain and COMP steps (tt)
  python3 sweep.py NETLIST range      full scale and linearity at each RANGE setting (tt)
  python3 sweep.py NETLIST corners [RANGE]
                                      process x temperature x supply: density and gain
  python3 sweep.py NETLIST clock      clock rate x electrode size
  python3 sweep.py NETLIST enable     EN low: electrode grounded, BIT low, supply off
  python3 sweep.py NETLIST mc RANGE [N] [SEED0] [NCYC]
                                      Monte Carlo mismatch (tt_mm, 27 C, 1.8 V): N samples,
                                      COMP calibrated per sample, then the gain measured
                                      over NCYC cycles (default 160; one count is then
                                      ~2.8 % of the gain, 1024 resolves ~0.4 %)
  python3 sweep.py NETLIST read [N]   readout: ones counted in N cycles (default 1024)
                                      for 15/16/17 pF and 35/36/37 pF electrodes

NETLIST is either the xschem netlist of captouch_sdm (`make netlist`) or the
flat parasitic extraction of the full tile (`make pex`), which is wrapped
automatically. Decks and raw data go to ./runs. Exits non-zero on failure.
Runs up to $JOBS (default 12) single-threaded ngspice processes in parallel.

The output BIT is sampled once per clock; its density (fraction of ones) is
  D = (Cx * VCM - CC * (VDPWR - VCM)) / (CF * (VDPWR - VCM)),  VCM = VDPWR / N,
  N = 6, 12, 24, 48 for RANGE = 0..3, CC = COMP x 0.2 pF, CF = (GAIN + 1) x 0.2 pF,
i.e. about (Cx / 1 pF / M - COMP) / (GAIN + 1), clipped to 0..1, where
M = (N - 1) / 5 = 1, 2.2, 4.6, 9.4 multiplies the full scale.
"""
import os
import re
import subprocess
import sys
from concurrent.futures import ThreadPoolExecutor

PDK = os.path.join(os.environ.get("PDK_ROOT", os.path.expanduser("~/.ciel")),
                   os.environ.get("PDK", "sky130A"))
LIB = f"{PDK}/libs.tech/combined/sky130.lib.spice"
STDCELLS = f"{PDK}/libs.ref/sky130_fd_sc_hd/spice/sky130_fd_sc_hd.spice"
HERE = os.path.dirname(os.path.abspath(__file__))
RUNS = os.path.join(HERE, "runs")
NGSPICE = os.environ.get("NGSPICE", "ngspice")
JOBS = int(os.environ.get("JOBS", min(12, os.cpu_count() or 1)))
PORTMAP = {"VDPWR": "vdd", "VGND": "0", "EN": "en", "CLK": "clk", "X": "x", "BIT": "bit",
           **{f"C{i}": f"c{i}" for i in range(5)}, **{f"G{i}": f"g{i}" for i in range(2)},
           "R0": "r0", "R1": "r1"}
# TT pin of each core port (for the extracted tile)
TILE = {"VDPWR": "VDPWR", "VGND": "VGND", "EN": "ui_in_0", "CLK": "clk", "X": "ua_0",
        "BIT": "uo_out_0", **{f"C{i}": f"ui_in_{i + 1}" for i in range(5)},
        "G0": "ui_in_6", "G1": "ui_in_7", "R0": "uio_in_0", "R1": "uio_in_1"}


def dut(netlist):
    """Return (include line, port order) for a subckt captouch_sdm."""
    text = open(netlist).read()
    m = re.search(r"^\.subckt captouch_sdm\s+(.*(?:\n\+.*)*)", text, re.M | re.I)
    if m:
        ports = m.group(1).replace("\n+", " ").split()
        return f".include {os.path.abspath(netlist)}", ports
    # flat extraction of the whole tile: wrap it, mapping TT pins to core ports
    body = [l for l in text.splitlines() if not l.startswith((".end", "*"))]
    body = re.sub(r"\[(\d+)\]", r"_\1", "\n".join(body))
    body = body.replace(" **FLOATING", "")
    ports = list(TILE)
    path = os.path.join(RUNS, "pex_wrapped.spice")
    text = (".option rshunt=1e12\n"
            f".subckt captouch_sdm {' '.join(TILE[p] for p in ports)}\n{body}\n.ends\n")
    if not os.path.exists(path) or open(path).read() != text:
        with open(path, "w") as f:
            f.write(text)
    return f".include {path}", ports


MULT = [1.0, 2.2, 4.6, 9.4]          # full scale relative to RANGE = 0 (ideal)
# Supply draw of a valid run (VDPWR drives the circuit; healthy runs draw
# several uA to a few tens of uA). The stock xhigh_po model's body resistance,
#   rbody * (1.1228 - 0.1228 * sqrt(1 + (1.304 * |V| * Efac)^2)),
# reaches zero at 43 V for a 0.35 x 2.42 um segment (131 V at L = 10) and is
# negative above. The circuit equations therefore have a second, unphysical
# solution with the divider at hundreds of volts; on it the negative segment
# is a power source and the supply current reverses (mA into VDPWR). A Newton
# iteration can land there at a clock edge (seen once at reltol 1e-4: hh,
# -40 C, 1.62 V, RANGE 3: V48 from 0.03 V to 44 V in one 31 ps step), or in
# the very first step from the all-zero `uic` start (ff, 27 C, 1.8 V, 125 kHz:
# the disabled divider at -1.9 kV and +61 V before EN rises, 2.3 mA drawn,
# the same at reltol 1e-5). Such a run is not a solution of the physical
# circuit: it is redone at reltol 1e-5, starting from a computed operating
# point instead of `uic`, under its own tag, and listed at the end of the output.
IDRAW_OK = (1e-6, 300e-6)
RETRIED = []


def run(dutinfo, corner="tt", temp=27, vdd=1.8, cx=11e-12, comp=10, gain=1, rng=0, fclk=250e3,
        ncyc=200, skip=40, mode="osc", seed=None, extra="", xgnd="0", reltol="1e-4", uic=True):
    include, ports = dutinfo
    # separate files per netlist
    which = "pex" if os.path.basename(include.split()[-1]).startswith("pex") else "sch"
    tag = f"{which}_{mode}_{corner}_{temp}_{vdd}_{cx * 1e12:g}p_c{comp}_g{gain}_r{rng}_{fclk / 1e3:g}k".replace("-", "m")
    if seed is not None:            # mismatch sample: same seed, same devices
        tag += f"_s{seed}"
    if reltol != "1e-4":            # rerun of a run that left the physical solution
        tag += f"_rt{reltol}".replace("-", "m")
    if not uic:                     # ... and started from an operating point
        tag += "_op"
    deck = os.path.join(RUNS, tag + ".spice")
    T = 1 / fclk
    tr = min(T / 200, 2e-9)
    if mode == "enable":
        ncyc = int(300e-6 / T)
        ven = f"PWL(0 0 {T} 0 {T + 1e-9} {vdd} 100u {vdd} 100.01u 0)"
        meas = (f"meas tran xoff max v(x) from=150u to={ncyc * T}\n"
                f"meas tran boff max v(bit) from=150u to={ncyc * T}\n"
                f"meas tran ioff avg i(VDD) from=200u to={ncyc * T}\n"
                f"meas tran ion avg i(VDD) from=50u to=100u\n")
    else:
        ven = f"PWL(0 0 {T} 0 {T + 1e-9} {vdd})"
        meas = f"meas tran iavg avg i(VDD) from={skip * T} to={ncyc * T}\n"
    tstop = (ncyc + 0.5) * T
    bits = "".join(f"VC{i} c{i} 0 {vdd if comp >> i & 1 else 0}\n" for i in range(5))
    bits += "".join(f"VG{i} g{i} 0 {vdd if gain >> i & 1 else 0}\n" for i in range(2))
    bits += "".join(f"VR{i} r{i} 0 {vdd if rng >> i & 1 else 0}\n" for i in range(2))
    src = include.split()[-1]
    out = f"wrdata {deck}.dat v(clk) v(bit)\n{meas}"
    if ncyc > 1000:         # long (noise) runs: measure first, then write a 10 ns grid only
        out = f"{meas}linearize v(clk) v(bit)\nwrdata {deck}.dat v(clk) v(bit)\n"
    # keep only what is read: with every node vector in memory an 8000-cycle
    # noise run grew past 6 GB, and a 1000-cycle post-layout run to about 4 GB
    keep = "save v(clk) v(bit) v(x) i(VDD)\n"
    text = (f"""* captouch sigma-delta {tag}
{f".option seed={seed}" + chr(10) if seed is not None else ""}* dut {src} {os.path.getmtime(src):.0f} {os.path.getsize(src)}
.lib {LIB} {corner}
.include {STDCELLS}
{include}
.temp {temp}
VDD vdd 0 {vdd}
VEN en 0 {ven}
VCK clk 0 PULSE(0 {vdd} {T / 2} {tr} {tr} {T / 2 - tr} {T})
{bits}* TT analog pin path (< 500 ohm, a few pF) and the electrode
Rpad x pad 500
Cpin x {xgnd} 1p
Cx pad {xgnd} {cx}
Cload bit 0 2p
X1 {' '.join(PORTMAP[p] for p in ports)} captouch_sdm
{extra}* gear: trapezoidal integration rings on fast switching edges
* reltol 1e-4: at the default 1e-3 a fast clock edge (ff, -40 C, 1.98 V) can
* move the 8 nodes of the lower xhigh_po divider by tens of volts in one
* step; above about 43 V per segment the PDK model's resistance goes
* negative and the run stays on that second, unphysical solution
* klu: sparse solver for the R+C extraction (same results, about 2x faster)
.option method=gear reltol={reltol} klu
.control
{keep}tran {T / 100} {tstop}{' uic' if uic else ''}
{out}.endc
.end
""")
    # reuse an earlier run of the identical deck (same DUT file, same settings)
    cached = (os.path.exists(deck) and open(deck).read() == text and
              os.path.exists(deck + ".out") and os.path.exists(deck + ".dat"))
    if cached:
        out = open(deck + ".out").read()
    else:
        with open(deck, "w") as f:
            f.write(text)
        for old in (deck + ".dat", deck + ".out"):     # never read a stale result
            if os.path.exists(old):
                os.remove(old)
        env = dict(os.environ, OMP_NUM_THREADS="1")
        out = subprocess.run([NGSPICE, "-b", deck], capture_output=True, text=True, env=env).stdout
        with open(deck + ".out", "w") as f:
            f.write(out)

    def g(k):
        m = re.search(rf"^{k}\s*=\s*([-+0-9.eE]+)", out, re.M)
        return float(m.group(1)) if m else None
    r = dict(corner=corner, temp=temp, vdd=vdd, cx=cx, comp=comp, gain=gain, rng=rng, fclk=fclk)
    if mode == "enable":
        r.update(xoff=g("xoff"), boff=g("boff"), ioff=-(g("ioff") or 0), ion=-(g("ion") or 0))
        return r
    d = None
    if g("iavg") is None:           # ngspice failed: no result
        r.update(d=None, iavg=0.0)
        return r
    try:
        # BIT just before each rising clock edge: the decision used in that phi2
        smp, ck0, bt0 = [], None, None
        with open(deck + ".dat") as fh:          # streamed: long noise runs are large
            for line in fh:
                a = line.split()
                ck, bt = float(a[1]), float(a[3])
                if ck0 is not None and ck0 < vdd / 2 <= ck:
                    smp.append(1 if bt0 > vdd / 2 else 0)
                ck0, bt0 = ck, bt
        smp = smp[skip:]
        d = sum(smp) / len(smp) if len(smp) > 20 else None
        r["bits"] = smp
    except OSError:
        pass
    r.update(d=d, iavg=-(g("iavg") or 0))
    if not IDRAW_OK[0] < r["iavg"] < IDRAW_OK[1]:   # off the physical solution (see IDRAW_OK)
        if reltol == "1e-4":
            RETRIED.append(f"{tag}: {r['iavg'] * 1e6:.1f} uA")
            return run(dutinfo, corner, temp, vdd, cx, comp, gain, rng, fclk, ncyc, skip, mode,
                       seed, extra, xgnd, reltol="1e-5", uic=False)
        r["d"] = None                               # still invalid: report as missing data
    return r


def runall(dutinfo, jobs, mode="osc"):
    with ThreadPoolExecutor(max_workers=JOBS) as ex:
        return list(ex.map(lambda j: run(dutinfo, mode=mode, **j), jobs))


def fit(xs, ys):
    n = len(xs)
    mx, my = sum(xs) / n, sum(ys) / n
    k = sum((x - mx) * (y - my) for x, y in zip(xs, ys)) / sum((x - mx) ** 2 for x in xs)
    return k, max(abs(y - (my + k * (x - mx))) for x, y in zip(xs, ys))


def main():
    if len(sys.argv) < 3:
        sys.exit(__doc__)
    os.makedirs(RUNS, exist_ok=True)
    dutinfo = dut(sys.argv[1])
    mode = sys.argv[2]
    bad = 0
    if mode == "transfer":
        # calibrate COMP as in use (the 10.4 pF baseline reads low in the window),
        # then place every test point from the measured zero and slope, so none
        # of them clips whatever the offset
        base, comp = 10.4, 10
        for _ in range(4):
            d0 = run(dutinfo, cx=base * 1e-12, comp=comp)["d"]
            if d0 is None or 0.02 <= d0 <= 0.6:
                break
            comp += 1 if d0 > 0.6 else -1
        d1 = run(dutinfo, cx=(base + 0.6) * 1e-12, comp=comp)["d"]
        if d0 is None or d1 is None or d1 <= d0:
            sys.exit("FAIL: no usable operating point")
        k = (d1 - d0) / 0.6
        x0 = base - d0 / k                      # electrode C where D = 0 (GAIN = 1)
        pt = lambda dd, g: round(x0 + dd * (g + 1) / (2 * k), 3)
        cxs = [pt(dd, 1) for dd in (0.15, 0.3, 0.5, 0.7, 0.85)]
        jobs = [dict(cx=c * 1e-12, comp=comp, gain=1) for c in cxs]
        jobs += [dict(cx=pt(dd, 0) * 1e-12, comp=comp, gain=0) for dd in (0.25, 0.75)]
        jobs += [dict(cx=pt(dd, 3) * 1e-12, comp=comp, gain=3) for dd in (0.2, 0.8)]
        jobs += [dict(cx=cxs[3] * 1e-12, comp=comp + 1, gain=1)]
        res = runall(dutinfo, jobs)
        print(f"{'Cx [pF]':>8}{'COMP':>6}{'GAIN':>6}{'density':>9}{'I [uA]':>8}")
        for r in res:
            print(f"{r['cx'] * 1e12:8.2f}{r['comp']:6}{r['gain']:6}"
                  f"{r['d'] if r['d'] is not None else float('nan'):9.3f}{r['iavg'] * 1e6:8.1f}")
        if any(r["d"] is None for r in res):
            sys.exit("FAIL: missing data")
        k1, err = fit(cxs, [r["d"] for r in res[:5]])
        k0 = (res[6]["d"] - res[5]["d"]) / (res[6]["cx"] - res[5]["cx"]) * 1e-12
        k3 = (res[8]["d"] - res[7]["d"]) / (res[8]["cx"] - res[7]["cx"]) * 1e-12
        step = res[3]["d"] - res[9]["d"]
        print(f"COMP = {comp} cancels the electrode up to {x0:.2f} pF (+ 1 pF pin); full scale "
              f"{1 / k1:.2f} pF at GAIN = 1")
        print(f"GAIN=1: {k1:.3f} of full scale per pF, max deviation from a line {err:.3f}")
        print(f"GAIN=0: {k0:.3f}/pF, GAIN=3: {k3:.3f}/pF (ideal ratio 4: {k0 / k3:.2f})")
        print(f"COMP +1 shifts the density by {-step:.3f} (ideal -1/(GAIN+1) = -0.5)")
        clipped = any(not 0.0 < r["d"] < 1.0 for r in res)
        bad += clipped or not (0.36 < k1 < 0.60 and err < 0.03 and 3.4 < k0 / k3 < 4.6
                               and 0.36 < step < 0.62)
        print(f"{len(res)} runs{', some clipped' if clipped else ''}, {'ok' if not bad else 'FAIL'}")
    elif mode == "corners":
        # The rescap corners move the MIM capacitance by about +-11 % against the
        # fixed electrode, i.e. the baseline by about one COMP code. As in use,
        # COMP is recalibrated per condition until the baseline reads inside the
        # window; then the gain is measured over a step of about 1/4 full scale.
        # RANGE = 0: 10.4 pF + 0.5 pF; RANGE = 3: 26 pF + 4.7 pF (GAIN = 1).
        rng = int(sys.argv[3]) if len(sys.argv) > 3 else 0
        m = MULT[rng]
        base, step = (10.4, 0.5) if rng < 2 else (26.0, round(0.5 * m, 1))
        comp0 = max(0, round((base + 1) / (1.05 * m)) - 1)
        conds = [(c, t, v) for c in ("tt", "ss", "ff", "sf", "fs", "ll", "hh", "ss_hh", "ff_ll")
                 for t, v in ((-40, 1.98), (27, 1.8), (85, 1.62), (-40, 1.62), (85, 1.98))]
        comp = {cd: comp0 for cd in conds}
        final = {}
        for _ in range(4):
            todo = [cd for cd in conds if cd not in final]
            if not todo:
                break
            res = runall(dutinfo, [dict(corner=c, temp=t, vdd=v, cx=base * 1e-12, comp=comp[(c, t, v)],
                                        rng=rng) for c, t, v in todo])
            for cd, r in zip(todo, res):
                if r["d"] is None or 0.05 < r["d"] < 0.6 or (comp[cd] == 0 and r["d"] <= 0.05):
                    final[cd] = r
                else:
                    comp[cd] += 1 if r["d"] >= 0.6 else -1
        hi = runall(dutinfo, [dict(corner=c, temp=t, vdd=v, cx=(base + step) * 1e-12,
                                   comp=comp[(c, t, v)], rng=rng) for c, t, v in conds])
        print(f"RANGE = {rng}, GAIN = 1, baseline {base} pF, step {step} pF")
        print(f"{'corner':7}{'T':>5}{'VDD':>6}{'COMP':>6}{'D(base)':>9}{'D(+step)':>10}"
              f"{'FS/pF':>8}{'FS [pF]':>9}{'I [uA]':>8}")
        ks = []
        for cd, b in zip(conds, hi):
            a = final.get(cd)
            ok = a is not None and a["d"] is not None and b["d"] is not None
            k = (b["d"] - a["d"]) / step if ok else 0
            # gain window: nominal 0.48 /pF before layout, 0.40 after (routing
            # capacitance), times 0.9 .. 1.12 for the MIM corners (+-11 %)
            ok = ok and 0.05 < a["d"] < 0.6 and 0.30 < k * m < 0.60
            bad += not ok
            ks.append(k)
            print(f"{cd[0]:7}{cd[1]:5}{cd[2]:6}{comp[cd]:6}{(a or {}).get('d') or 0:9.3f}{b['d'] or 0:10.3f}"
                  f"{k:8.4f}{1 / k if k > 0 else 0:9.2f}{(a or b)['iavg'] * 1e6:8.1f}{'' if ok else '  FAIL'}")
        print(f"gain = {min(ks):.4f} .. {max(ks):.4f} of full scale per pF, full scale "
              f"{1 / max(ks):.2f} .. {1 / min(ks) if min(ks) > 0 else float('inf'):.2f} pF (GAIN = 1); "
              f"COMP = {min(comp.values())} .. {max(comp.values())}")
        print(f"{len(conds) - bad}/{len(conds)} conditions passed")
    elif mode == "range":
        # per RANGE: calibrate COMP on a baseline electrode, then three points
        # across the range (GAIN = 1) give full scale and linearity; RANGE = 3
        # also at GAIN = 3, the widest setting
        def setting(rng, gain, base):
            m = MULT[rng]
            comp = max(0, round((base + 1) / (1.05 * m)) - 1)
            fs = 1.05 * m * (gain + 1)
            for _ in range(5):
                d0 = run(dutinfo, cx=base * 1e-12, comp=comp, gain=gain, rng=rng)["d"]
                # window wider than one COMP step (1/(GAIN + 1)), so this converges
                if d0 is None or 0.02 <= d0 <= 0.55 or (comp == 0 and d0 < 0.02):
                    break
                comp += 1 if d0 > 0.55 else -1
            return rng, gain, base, comp, d0, fs
        sets = [(0, 1, 10.4), (1, 1, 10.4), (2, 1, 26.0), (3, 1, 26.0), (3, 3, 26.0)]
        with ThreadPoolExecutor(max_workers=JOBS) as ex:
            cal = list(ex.map(lambda a: setting(*a), sets))
        if any(c[4] is None for c in cal):
            sys.exit("FAIL: no usable operating point")
        jobs = []
        for rng, gain, base, comp, d0, fs in cal:
            # place the points from the calibrated baseline with the ideal slope
            jobs += [dict(cx=(base + (dd - d0) * fs) * 1e-12, comp=comp, gain=gain, rng=rng)
                     for dd in (0.2, 0.5, 0.8)]
        res = runall(dutinfo, jobs)
        print(f"{'RANGE':>5}{'GAIN':>5}{'COMP':>5}{'Cx [pF]':>24}{'density':>22}{'FS [pF]':>9}"
              f"{'x RANGE0':>9}{'ideal':>7}{'lin.err':>8}")
        fs0 = None
        for i, (rng, gain, base, comp, d0, fs) in enumerate(cal):
            rr = res[3 * i:3 * i + 3]
            if any(r["d"] is None for r in rr):
                bad += 1
                print(f"{rng:5}{gain:5}{comp:5}  missing data  FAIL")
                continue
            xs = [r["cx"] * 1e12 for r in rr]
            ds = [r["d"] for r in rr]
            k, err = fit(xs, ds)
            fsm = 1 / k if k > 0 else float("inf")
            if (rng, gain) == (0, 1):
                fs0 = fsm
            ratio = fsm / fs0 / (gain + 1) * 2 if fs0 else 0
            ok = k > 0 and err < 0.03 and all(0.0 < d < 1.0 for d in ds) and \
                0.85 < ratio / MULT[rng] < 1.15
            bad += not ok
            print(f"{rng:5}{gain:5}{comp:5}{' '.join(f'{x:7.2f}' for x in xs):>24}"
                  f"{' '.join(f'{d:6.3f}' for d in ds):>22}{fsm:9.2f}{ratio:9.2f}{MULT[rng]:7.1f}"
                  f"{err:8.3f}{'' if ok else '  FAIL'}")
        print(f"{len(cal) - bad}/{len(cal)} settings passed")
    elif mode == "clock":
        # small and large electrode; COMP calibrated once at 250 kHz, as in use;
        # 62.5 to 250 kHz must pass, 500 kHz is shown for information only
        comps = {}
        for c in (4.0, 30.0):
            cc = int(c) - 1
            for _ in range(5):
                d0 = run(dutinfo, cx=c * 1e-12, comp=cc, fclk=250e3)["d"]
                if d0 is None or 0.15 <= d0 <= 0.65:
                    break
                cc += 1 if d0 > 0.65 else -1
            comps[c] = cc
        jobs = [dict(cx=(c + dc) * 1e-12, comp=comps[c], fclk=f) for f in (62.5e3, 125e3, 250e3, 500e3)
                for c in (4.0, 30.0) for dc in (0.0, 0.5)]
        res = runall(dutinfo, jobs)
        print(f"{'f [kHz]':>8}{'Cx [pF]':>9}{'COMP':>6}{'density':>9}{'gain/pF':>9}")
        for i in range(0, len(res), 2):
            a, b = res[i], res[i + 1]
            ok = a["d"] is not None and b["d"] is not None
            k = (b["d"] - a["d"]) / 0.5 if ok else 0
            ok = ok and 0.38 < k < 0.58
            info = a["fclk"] > 250e3
            bad += not ok and not info
            print(f"{a['fclk'] / 1e3:8g}{a['cx'] * 1e12:9.1f}{a['comp']:6}{a['d'] or 0:9.3f}{k:9.3f}"
                  f"{'' if ok else ' (outside 0.38..0.58)' if info else '  FAIL'}")
        n = sum(1 for r in res[::2] if r["fclk"] <= 250e3)
        print(f"{n - bad}/{n} passed (62.5 .. 250 kHz)")
    elif mode == "mc":
        # Random mismatch of every device (MOS Vth, MIM capacitance, xhigh_po
        # resistance; the PDK's tt_mm section), one ngspice seed per sample. As
        # in use, COMP is calibrated per sample until the baseline reads inside
        # the window; then the gain is measured over the same step as `corners`.
        rng = int(sys.argv[3]) if len(sys.argv) > 3 else 0
        n = int(sys.argv[4]) if len(sys.argv) > 4 else 100
        seed0 = int(sys.argv[5]) if len(sys.argv) > 5 else 1
        ncount = int(sys.argv[6]) if len(sys.argv) > 6 else 160
        m = MULT[rng]
        base, step = (10.4, 0.5) if rng < 2 else (26.0, round(0.5 * m, 1))
        comp0 = max(0, round((base + 1) / (1.05 * m)) - 1)
        seeds = list(range(seed0, seed0 + n))
        comp = {sd: comp0 for sd in seeds}
        final = {}
        for _ in range(5):
            todo = [sd for sd in seeds if sd not in final]
            if not todo:
                break
            res = runall(dutinfo, [dict(corner="tt_mm", cx=base * 1e-12, comp=comp[sd], rng=rng, seed=sd)
                                   for sd in todo])
            for sd, r in zip(todo, res):
                if r["d"] is None or 0.05 < r["d"] < 0.6 or (comp[sd] == 0 and r["d"] <= 0.05) \
                        or (comp[sd] == 31 and r["d"] >= 0.6):
                    final[sd] = r
                else:
                    comp[sd] += 1 if r["d"] >= 0.6 else -1
        long = dict(ncyc=ncount + 40) if ncount != 160 else {}
        if long:            # COMP found at 160 cycles; measure base and step over ncount
            got = runall(dutinfo, [dict(corner="tt_mm", cx=base * 1e-12, comp=comp[sd], rng=rng, seed=sd,
                                        **long) for sd in seeds if sd in final])
            final = dict(zip([sd for sd in seeds if sd in final], got))
        hi = runall(dutinfo, [dict(corner="tt_mm", cx=(base + step) * 1e-12, comp=comp[sd], rng=rng, seed=sd,
                                   **long) for sd in seeds])
        print(f"RANGE = {rng}, GAIN = 1, tt_mm 27 C 1.8 V, baseline {base} pF, step {step} pF, "
              f"seeds {seeds[0]}..{seeds[-1]}, {ncount} cycles")
        print(f"{'seed':>5}{'COMP':>6}{'D(base)':>9}{'D(+step)':>10}{'FS [pF]':>9}{'x0 [pF]':>9}")
        fss, x0s, ks = [], [], []
        for sd, b in zip(seeds, hi):
            a = final.get(sd)
            ok = a is not None and a["d"] is not None and b["d"] is not None
            k = (b["d"] - a["d"]) / step if ok else 0
            ok = ok and 0.05 < a["d"] < 0.6 and 0.30 < k * m < 0.60
            bad += not ok
            x0 = base - a["d"] / k if k > 0 else float("nan")   # electrode C read as D = 0
            if k > 0:
                fss.append(1 / k); x0s.append(x0 - comp[sd] * 1.05 * m); ks.append(k * m)
            print(f"{sd:5}{comp[sd]:6}{(a or {}).get('d') or 0:9.3f}{b['d'] or 0:10.3f}"
                  f"{1 / k if k > 0 else 0:9.2f}{x0:9.2f}{'' if ok else '  FAIL'}")
        if fss:
            mu = sum(fss) / len(fss)
            sd_ = (sum((f - mu) ** 2 for f in fss) / max(1, len(fss) - 1)) ** 0.5
            mx = sum(x0s) / len(x0s)
            sx = (sum((x - mx) ** 2 for x in x0s) / max(1, len(x0s) - 1)) ** 0.5
            hist = {c: list(comp.values()).count(c) for c in sorted(set(comp.values()))}
            print(f"full scale {mu:.2f} pF, sigma {sd_:.2f} pF ({100 * sd_ / mu:.1f} %), "
                  f"range {min(fss):.2f} .. {max(fss):.2f} pF")
            print(f"baseline offset (x0 - COMP step x COMP) sigma {sx:.3f} pF; COMP codes {hist}")
        print(f"{n - bad}/{n} samples passed")
    elif mode == "read":
        # Readout testbench: what a counter on uo_out[0] reads, the number of
        # ones in N clock cycles (N even: the OTA chopper alternates every
        # cycle), for 15/16/17 pF and 35/36/37 pF electrodes. First at one
        # setting that covers all six, then at a finer setting per group.
        # "pF read" converts each count back with a two-point calibration on the
        # smallest and largest electrode of its group, as a user would with two
        # known capacitors. Device noise is off (see noise.py).
        n = int(sys.argv[3]) if len(sys.argv) > 3 else 1024
        if n % 2:
            sys.exit("N must be even (the chopper alternates every cycle)")
        skip = 40
        groups = [((15, 16, 17, 35, 36, 37), 3, 3, 1),        # electrodes, RANGE, GAIN, COMP
                  ((15, 16, 17), 2, 1, 2),
                  ((35, 36, 37), 3, 1, 2)]
        jobs = [dict(cx=c * 1e-12, rng=rg, gain=gn, comp=cp, ncyc=skip + n, skip=skip)
                for cs, rg, gn, cp in groups for c in cs]
        res = iter(runall(dutinfo, jobs, mode="read"))
        print(f"count = ones in {n} cycles (after {skip} to settle), 250 kHz, tt 27 C 1.8 V")
        print(f"{'RANGE':>5}{'GAIN':>5}{'COMP':>5}{'Cx [pF]':>9}{'count':>7}{'density':>9}"
              f"{'counts/pF':>11}{'pF read':>9}")
        for cs, rg, gn, cp in groups:
            rs = [next(res) for _ in cs]
            cnt = [sum(r["bits"]) if r["d"] is not None and len(r["bits"]) == n else None
                   for r in rs]
            ok = all(c is not None and 0 < c < n for c in cnt)
            k = (cnt[-1] - cnt[0]) / (cs[-1] - cs[0]) if ok else 0
            for i, (cx, c) in enumerate(zip(cs, cnt)):
                per = (c - cnt[i - 1]) / (cx - cs[i - 1]) if ok and i else None
                ok = ok and (per is None or per > 4)        # 1 pF resolved by several counts
                rd = cs[0] + (c - cnt[0]) / k if k > 0 else float("nan")
                print(f"{rg:5}{gn:5}{cp:5}{cx:9.1f}{c if c is not None else -1:7}"
                      f"{c / n if c is not None else float('nan'):9.4f}"
                      f"{f'{per:.1f}' if per is not None else '':>11}{rd:9.2f}")
            bad += not ok
            print(f"{'':15}{'ok' if ok else 'FAIL: clipped, missing or 1 pF not resolved'}")
    elif mode == "enable":
        res = runall(dutinfo, [dict(corner=c) for c in ("tt", "ss", "ff")], mode="enable")
        print(f"{'corner':7}{'X off [V]':>11}{'BIT off [V]':>13}{'I off':>12}{'I on':>10}")
        for r in res:
            ok = (r["xoff"] is not None and r["xoff"] < 0.01 and r["boff"] < 0.1
                  and r["ioff"] < 1e-7)
            bad += not ok
            print(f"{r['corner']:7}{r['xoff'] or 0:11.2e}{r['boff'] or 0:13.2e}"
                  f"{r['ioff'] * 1e9:10.2f}nA{r['ion'] * 1e6:8.1f}uA  {'ok' if ok else 'FAIL'}")
    else:
        sys.exit(__doc__)
    for t in dict.fromkeys(RETRIED):              # once per deck
        print(f"rerun at reltol 1e-5 from an operating point (supply draw at 1e-4 outside {IDRAW_OK[0] * 1e6:g}.."
              f"{IDRAW_OK[1] * 1e6:g} uA, divider off the physical solution): {t}")
    sys.exit(1 if bad else 0)


if __name__ == "__main__":
    main()
