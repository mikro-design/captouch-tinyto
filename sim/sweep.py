#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
"""ngspice sweeps for the captouch relaxation oscillator.

  python3 sweep.py NETLIST cap       electrode capacitance x RANGE at tt/27C/1.8V
  python3 sweep.py NETLIST corners   process x temperature x supply corners
  python3 sweep.py NETLIST enable    EN low: oscillator stops, electrode grounded

NETLIST is either the xschem netlist of captouch_core (`make netlist`) or the
flat parasitic extraction of the full tile (`make pex`), which is wrapped
automatically. Decks and raw data go to ./runs. Exits non-zero on failure.
Runs up to $JOBS (default 8) ngspice processes in parallel.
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
RUNS = os.path.join(os.path.dirname(os.path.abspath(__file__)), "runs")
NGSPICE = os.environ.get("NGSPICE", "ngspice")


def dut(netlist):
    """Return an include line defining captouch_core(VDPWR VGND EN RANGE X OSC)."""
    text = open(netlist).read()
    if re.search(r"^\.subckt captouch_core\b", text, re.M | re.I):
        return f".include {os.path.abspath(netlist)}"
    # flat extraction of the whole tile: wrap it, mapping TT pins to core ports
    body = [l for l in text.splitlines() if not l.startswith((".end", "*"))]
    body = re.sub(r"\[(\d+)\]", r"_\1", "\n".join(body))
    body = body.replace(" **FLOATING", "")
    path = os.path.join(RUNS, "pex_wrapped.spice")
    with open(path, "w") as f:
        f.write(".option rshunt=1e12\n"
                ".subckt captouch_core VDPWR VGND ui_in_0 ui_in_1 ua_0 uo_out_0\n"
                f"{body}\n.ends\n")
    return f".include {path}"


def run(include, corner, temp, vdd, cx, rng, mode="osc"):
    i_est = 3.2e-6 if rng else 1e-6
    f_est = i_est / (2 * (cx + 1e-12) * 0.75)
    tstop = 400e-6 if mode == "enable" else 3e-6 + 11 / (f_est * 0.45)
    tag = f"{mode}_{corner}_{temp}_{vdd}_{cx * 1e12:g}p_{rng}".replace("-", "m")
    deck = os.path.join(RUNS, tag + ".spice")
    if mode == "enable":
        ven = f"PWL(0 0 2u 0 2.1u {vdd} 150u {vdd} 150.1u 0)"
        meas = ("meas tran xoff max v(x) from=300u to=400u\n"
                "meas tran ioff avg i(VDD) from=300u to=400u\n"
                "meas tran ion avg i(VDD) from=50u to=150u\n")
    else:
        ven = f"PWL(0 0 2u 0 2.1u {vdd})"
        meas = (f"meas tran vmax max v(x) from={tstop * 0.4} to={tstop}\n"
                f"meas tran vmin min v(x) from={tstop * 0.4} to={tstop}\n"
                f"meas tran iavg avg i(VDD) from={tstop * 0.4} to={tstop}\n"
                f"wrdata {deck}.dat v(osc)\n")
    with open(deck, "w") as f:
        f.write(f"""* captouch {tag}
.lib {LIB} {corner}
.include {STDCELLS}
{include}
.temp {temp}
VDD vdd 0 {vdd}
VEN en 0 {ven}
VRG rng 0 {rng * vdd}
* TT analog pin path (< 500 ohm, < 5 pF) and the electrode
Rpad x pad 500
Cpin x 0 1p
Cx pad 0 {cx}
Cload osc 0 2p
X1 vdd 0 en rng x osc captouch_core
* gear: trapezoidal integration rings on the Schmitt edges and fakes glitches
.option method=gear
.control
tran {tstop / 20000} {tstop}
{meas}.endc
.end
""")
    out = subprocess.run([NGSPICE, "-b", deck], capture_output=True, text=True).stdout

    def g(k):
        m = re.search(rf"^{k}\s*=\s*([-+0-9.eE]+)", out, re.M)
        return float(m.group(1)) if m else None
    r = dict(corner=corner, temp=temp, vdd=vdd, cx=cx, rng=rng)
    if mode == "enable":
        r.update(xoff=g("xoff"), ioff=-(g("ioff") or 0), ion=-(g("ion") or 0))
        return r
    f = jit = None
    try:
        rows = [l.split() for l in open(deck + ".dat")]
        t = [float(a[0]) for a in rows]
        v = [float(a[1]) for a in rows]
        edges = [t[i + 1] for i in range(len(v) - 1) if v[i] < vdd / 2 <= v[i + 1]]
        per = [b - a for a, b in zip(edges, edges[1:])][2:]
        if len(per) >= 3:
            f = len(per) / sum(per)
            jit = (max(per) - min(per)) * f
    except OSError:
        pass
    r.update(f=f, jit=jit, vmin=g("vmin"), vmax=g("vmax"), iavg=-(g("iavg") or 0))
    return r


def main():
    if len(sys.argv) < 3:
        sys.exit(__doc__)
    os.makedirs(RUNS, exist_ok=True)
    inc = dut(sys.argv[1])
    mode = sys.argv[2]
    jobs = []
    if mode == "cap":
        jobs = [("tt", 27, 1.8, cx, rng) for rng in (0, 1)
                for cx in (4e-12, 10e-12, 20e-12, 22e-12, 50e-12)]
    elif mode == "corners":
        for c in ("tt", "ss", "ff", "sf", "fs", "ll", "hh", "ss_hh", "ff_ll"):
            for t, v in ((-40, 1.98), (27, 1.8), (85, 1.62), (-40, 1.62), (85, 1.98)):
                jobs += [(c, t, v, 50e-12, 0), (c, t, v, 4e-12, 1)]
    elif mode == "enable":
        jobs = [(c, 27, 1.8, 20e-12, 1) for c in ("tt", "ss", "ff")]
    else:
        sys.exit(__doc__)
    jobs_max = int(os.environ.get("JOBS", min(8, os.cpu_count() or 1)))
    with ThreadPoolExecutor(max_workers=jobs_max) as ex:
        res = list(ex.map(lambda j: run(inc, *j, mode="enable" if mode == "enable" else "osc"), jobs))

    bad = 0
    if mode == "enable":
        print(f"{'corner':7}{'X off [V]':>12}{'I off':>12}{'I on':>10}")
        for r in res:
            ok = r["xoff"] is not None and r["xoff"] < 0.01 and r["ioff"] < 1e-8
            bad += not ok
            print(f"{r['corner']:7}{r['xoff'] or 0:12.2e}{r['ioff'] * 1e9:10.3f}nA"
                  f"{r['ion'] * 1e6:8.2f}uA  {'ok' if ok else 'FAIL'}")
    else:
        print(f"{'corner':7}{'T':>5}{'VDD':>6}{'Cx':>6}{'RANGE':>6}{'f [kHz]':>9}"
              f"{'Vmin':>7}{'Vmax':>7}{'I [uA]':>8}{'jitter':>8}")
        for r in res:
            ok = r["f"] is not None and r["jit"] < 0.02
            bad += not ok
            f = f"{r['f'] / 1e3:9.1f}" if r["f"] else "     FAIL"
            print(f"{r['corner']:7}{r['temp']:5}{r['vdd']:6}{r['cx'] * 1e12:5.0f}p{r['rng']:6}{f}"
                  f"{r['vmin'] or 0:7.3f}{r['vmax'] or 0:7.3f}{r['iavg'] * 1e6:8.2f}"
                  f"{(r['jit'] or 0) * 100:7.2f}%{'' if ok else '  FAIL'}")
        fs = [r for r in res if r["f"]]
        for rng in (0, 1):
            sel = [r["f"] for r in fs if r["rng"] == rng]
            if sel and mode == "corners":
                print(f"RANGE={rng}: f = {min(sel) / 1e3:.1f} .. {max(sel) / 1e3:.1f} kHz")
    print(f"{len(res) - bad}/{len(res)} passed")
    sys.exit(1 if bad else 0)


if __name__ == "__main__":
    main()
