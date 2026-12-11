#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
"""Transient noise: resolution of a touch reading.

  python3 noise.py NETLIST [NCYC]

NETLIST as for sweep.py (schematic or extracted tile). NCYC clock cycles per
long run (default 8192). Decks and data go to ./runs; exits non-zero on
failure.

ngspice has no device noise in transient analysis, so the noise is injected
where it acts:

 1. OTA and everything that ends up at its input (VCM divider, bias): the
    input-referred spectrum from an ngspice .noise analysis of the circuit
    itself (thermal and flicker noise of every device; the xhigh_po body
    resistance is noiseless unless `enable_noisy_r` is set before parsing,
    see noise/.spiceinit), fitted to white + 1/f and applied as a trnoise
    source in series with the gate of MP2, between the chopper and the
    device, so the chopper modulates it as it does the OTA's own noise. The
    .noise analysis runs in one chop state; the lumped source also carries
    the VCM divider's (thermal, white) noise, which in the circuit is not
    chopped: for white noise the difference is the divider filter's droop at
    fclk / 2 (about 10 % at RANGE 0).
 2. Electrode (kT/C): when a switch opens it leaves a random charge on the
    electrode. Modelled as a random voltage in series with Cx and the pin
    capacitance, a new independent value in the middle of every half clock
    period, sigma = sqrt(kT / (Cx + Cpin)).
 3. COMP and GAIN capacitors (kT/C): the same, lumped into a random charge on
    the summing node S every half period, sigma = sqrt(kT (CC + CF)).
Not injected: comparator noise (shaped by the loop) and supply or clock noise
(ideal sources here).

Each setting runs twice with the same circuit, noise on and noise off
(quantization only). A reading is the count of ones over L cycles (sinc1,
a counter); its standard deviation divided by the gain is the resolution in
fF rms. L = 1024 uses overlapping windows (step L/4).
"""
import collections
import math
import os
import re
import subprocess
import sys
from concurrent.futures import ThreadPoolExecutor

import numpy as np

import sweep

HERE = os.path.dirname(os.path.abspath(__file__))
NOISEDIR = os.path.join(HERE, "noise")           # .spiceinit with enable_noisy_r
KT = 1.380649e-23 * 300.15
FCLK = 250e3
# trnoise sample time (6.3 MHz bandwidth, over 10x the loop bandwidth at
# 250 kHz). Not a round number: a trnoise breakpoint that coincides with a
# clock, enable or kT/C step (all on a 1 ns grid) up to rounding stops ngspice
# with "timestep too small"; see check_nt.
NT = 79.6371e-9
CPIN = 1e-12
CINJ = 0.1e-12
sweep.PORTMAP.update({"NGATE": "ngate", "NVG2": "nvg2", "NS": "ns", "NOUT": "nout", "NCH": "nch"})
SETTINGS = [(0, 0, 10.4), (0, 1, 10.4), (3, 1, 26.0), (3, 3, 26.0)]   # RANGE, GAIN, baseline [pF]


def noisy(netlist):
    """The DUT with the gate of MP2 on its own port VG2; the net that drove it
    (the chopper output), S, OUT and the chopper state CH brought out."""
    include, ports = sweep.dut(netlist)
    path = include.split(maxsplit=1)[1]
    text = open(path).read()
    pex = os.path.basename(path).startswith("pex")
    if pex:
        # nets of the extracted block: core/... (hierarchical extraction, nets named
        # after a device terminal) or core.... (flat extraction, nets labelled)
        m = re.search(r"^(X\S+ \S+ )(core[./](?:MP2[./]G|GP2)\S*)( \S+ \S+ sky130_fd_pr__pfet_01v8 .*)$",
                      text, re.M)
        # a net of the RC extraction is a resistor network: take its node with the
        # most connections (CH: also named after its driver, xch/Q)
        def node(names):
            c = collections.Counter(re.findall(
                rf"(?<!\S)(core[./](?:{names})(?:\.[nt]\d+)?)(?!\S)", text))
            return c.most_common(1)[0][0] if c else None
        extra = [m and m.group(2), "VG2", node("S"), node("OUT"), node(r"xch[./]Q|CH")]
    else:
        m = re.search(r"^(XMP2 \S+ )(\S+)( .*)$", text, re.M)
        extra = [m and m.group(2), "VG2", "S", "OUT", "CH"]
    if not m or not extra[-1]:
        sys.exit("noise.py: OTA input device MP2 or chopper net CH not found")
    text = text[:m.start()] + m.group(1) + "VG2" + m.group(3) + text[m.end():]
    hdr = re.search(r"^\.subckt captouch_sdm .*$", text, re.M)
    text = text[:hdr.end()] + " " + " ".join(extra) + text[hdr.end():]
    out = os.path.join(sweep.RUNS, ("pex" if pex else "sch") + "_noisy.spice")
    if not os.path.exists(out) or open(out).read() != text:
        with open(out, "w") as f:
            f.write(text)
    return f".include {out}", ports + ["NGATE", "NVG2", "NS", "NOUT", "NCH"]


def check_nt(tstop, T=1 / FCLK):
    """No trnoise breakpoint k NT within 1 fs of another breakpoint: clock
    edges (k T/2 + 0 / 2 ns), enable (T, T + 1 ns), kT/C steps (T/4 + k T/2 + 0 / 5 ns)."""
    t = np.arange(1, int(tstop / NT) + 2) * NT
    r = np.mod(t, T / 2)
    grid = np.array([0, 2e-9, T / 4, T / 4 + 5e-9, T / 2])
    near = np.min(np.abs(r[:, None] - grid[None, :]), axis=1)
    near = np.minimum(near, np.min(np.abs(t[:, None] - np.array([T, T + 1e-9])[None, :]), axis=1))
    if near.min() < 1e-15:
        sys.exit(f"noise.py: trnoise step {NT} hits a breakpoint at {t[np.argmin(near)]:.9g} s")


def ngspice(deck, text, cwd=HERE):
    with open(deck, "w") as f:
        f.write(text)
    return subprocess.run([sweep.NGSPICE, "-b", deck], capture_output=True, text=True, cwd=cwd,
                          env=dict(os.environ, OMP_NUM_THREADS="1")).stdout


def trnoise_cal(alpha, tag=""):
    """Spectra of ngspice's trnoise at NT: white = PSD / (2 NA^2 NT) (1.0 if
    ideal), and c with flicker PSD = c NAMP^2 / f^alpha."""
    deck = os.path.join(sweep.RUNS, f"noise_trnoise_cal{tag}_a{alpha:.2f}_{os.getpid()}.spice")
    dat = deck + ".dat"
    ngspice(deck, f"""* trnoise calibration
.option seed=5
V1 w 0 dc 0 trnoise(1m {NT} 0 0)
V2 f 0 dc 0 trnoise(0 {NT} {alpha:.2f} 1m)
R1 w 0 1k
R2 f 0 1k
.control
tran {NT} {1e6 * NT:.6g}
linearize v(w) v(f)
wrdata {dat} v(w) v(f)
.endc
.end
""")
    from scipy.signal import welch
    d = np.loadtxt(dat)
    fs = 1 / (d[1, 0] - d[0, 0])
    fr, pw = welch(d[:, 1], fs=fs, nperseg=2 ** 17)
    _, pf = welch(d[:, 3], fs=fs, nperseg=2 ** 17)
    m = (fr > 1e3) & (fr < 3e6)
    white = pw[m].mean() / (2 * 1e-6 * NT)
    c = (fr[m] ** alpha * pf[m]).mean() / 1e-6
    return white, c


def ota_noise(nd, rng, gain, comp, cx):
    """Input-referred noise of the OTA (incl. VCM divider, bias) from .noise:
    returns frequencies, PSD [V^2/Hz]."""
    include, ports = nd
    # per process: several runs (noise.py, dynamic.py) may analyse the same setting at once
    deck = os.path.join(sweep.RUNS, f"noise_ac_{'pex' if 'pex' in include else 'sch'}_r{rng}_g{gain}_{os.getpid()}.spice")
    dat = deck + ".dat"
    vdd = 1.8
    bits = "".join(f"VC{i} c{i} 0 {vdd if comp >> i & 1 else 0}\n" for i in range(5))
    bits += "".join(f"VG{i} g{i} 0 {vdd if gain >> i & 1 else 0}\n" for i in range(2))
    bits += "".join(f"VR{i} r{i} 0 {vdd if rng >> i & 1 else 0}\n" for i in range(2))
    out = ngspice(deck, f"""* captouch OTA input-referred noise, RANGE {rng}
.lib {sweep.LIB} tt
.include {sweep.STDCELLS}
{include}
.temp 27
VDD vdd 0 {vdd}
VEN en 0 {vdd}
* clock held low: phase 1, electrode grounded, S on the integrator only
VCK clk 0 0
{bits}Rpad x pad 500
Cpin x 0 1p
Cx pad 0 {cx}
Cload bit 0 2p
X1 {' '.join(sweep.PORTMAP[p] for p in ports)} captouch_sdm
VNOTA nvg2 ngate dc 0 ac 1
* DC feedback for the operating point only (noiseless). OUT then sits at S,
* with the output stage in triode; with OUT level-shifted to 0.9 V the input
* noise is within 1 % up to 100 kHz and 5 % at 1 MHz
RDC ns nout 1G noisy=0
* chopper flip-flop: initial guess for its state (either state is valid; the
* OTA is symmetric)
.nodeset v(nch)=0
* .noise does not support KLU
.option sparse
.control
noise v(nout) VNOTA dec 20 10 1G
setplot noise1
wrdata {dat} inoise_spectrum
.endc
.end
""", cwd=NOISEDIR)
    if not os.path.exists(dat):
        sys.exit("noise.py: .noise failed\n" + out[-2000:])
    d = np.loadtxt(dat)
    return d[:, 0], d[:, 1] ** 2


def fit_noise(f, psd):
    """PSD = Sw + K / f^alpha. Sw: the highest level from 0.3 to 10 MHz (above
    that the closed loop filters it; taking the highest is conservative).
    K, alpha: straight line in log-log through PSD - Sw from 10 Hz to 30 kHz."""
    sw = psd[(f > 3e5) & (f < 1e7)].max()
    lo = (f > 10) & (f < 3e4) & (psd > 2 * sw)
    slope, icpt = np.polyfit(np.log(f[lo]), np.log(psd[lo] - sw), 1)
    alpha = min(1.99, max(0.01, -slope))
    return sw, math.exp(icpt), round(alpha, 2)


def pwl(name, n1, n2, values, T, ramp=5e-9):
    """Piecewise-linear source stepping to values[k] in the middle of half period k."""
    pts = [(0.0, 0.0)]
    for k, v in enumerate(values):
        t = k * T / 2 + T / 4
        pts += [(t, pts[-1][1]), (t + ramp, v)]
    body = " ".join(f"{t:.9g} {v:.4g}" for t, v in pts)
    words = body.split()
    lines = [" ".join(words[i:i + 16]) for i in range(0, len(words), 16)]
    return f"{name} {n1} {n2} PWL(\n+ " + "\n+ ".join(lines) + " )\n"


def stats(bits, k, ls=(64, 256, 1024)):
    """Std of the reading (count over L cycles) in pF rms, per window length."""
    b = np.array(bits, float)
    out = {}
    for L in ls:
        step = L if len(b) >= 16 * L else L // 4
        counts = np.array([b[i:i + L].sum() for i in range(0, len(b) - L + 1, step)])
        out[L] = (counts.std(ddof=1) / L / k, len(counts))
    return out


def prepare(dutinfo, nd, rng, gain, base, ncyc, T=1 / FCLK, pvt=None):
    """COMP, electrode, gain and the noise sources of one setting. pvt: corner,
    temp, vdd for the COMP and gain calibration (the .noise analysis stays at tt)."""
    pvt = pvt or {}
    m = sweep.MULT[rng]
    comp = max(0, round((base + 1) / (1.05 * m)) - 1)
    for _ in range(5):                       # COMP: baseline inside the range (200 cycles)
        d0 = sweep.run(dutinfo, cx=base * 1e-12, comp=comp, gain=gain, rng=rng, **pvt)["d"]
        if d0 is None or 0.02 <= d0 <= 0.98 or (comp == 0 and d0 < 0.02):
            break                            # (at GAIN = 0 one COMP step is ~ full scale)
        comp += 1 if d0 > 0.98 else -1
    fs = 1.05 * m * (gain + 1)
    cx = round(base + (0.45 - d0) * fs, 3)    # about 45 % of full scale
    a = sweep.run(dutinfo, cx=cx * 1e-12, comp=comp, gain=gain, rng=rng, **pvt)["d"]
    b = sweep.run(dutinfo, cx=(cx + 0.3 * fs) * 1e-12, comp=comp, gain=gain, rng=rng, **pvt)["d"]
    k = (b - a) / (0.3 * fs)                  # full scale per pF
    if not k > 0:
        sys.exit(f"noise.py: no gain at RANGE {rng} GAIN {gain} (COMP {comp}, D {a} -> {b})")
    f, psd = ota_noise(nd, rng, gain, comp, cx * 1e-12)
    sw, k1f, alpha = fit_noise(f, psd)
    white, c1f = trnoise_cal(alpha, f"_r{rng}_g{gain}")
    na = math.sqrt(sw / (2 * NT) / white)
    namp = math.sqrt(k1f / c1f)
    corner = (k1f / sw) ** (1 / alpha)
    fitted = sw + k1f / f ** alpha
    lo = (f > 10) & (f < 3e4)
    dev = np.abs(np.sqrt(fitted[lo] / psd[lo]) - 1).max()
    cc, cf = comp * 0.2e-12, (gain + 1) * 0.2e-12
    src = dict(na=na, alpha=alpha, namp=namp, sx=math.sqrt(KT / (cx * 1e-12 + CPIN)),
               si=math.sqrt(KT * (cc + cf)) / CINJ)
    ex = {on: sources(src, on, 1000 + 10 * rng + gain, ncyc, T) for on in (True, False)}
    txt = [f"RANGE {rng} GAIN {gain} COMP {comp} Cx {cx} pF: gain {k:.4f} FS/pF "
           f"(full scale {1 / k:.2f} pF)",
           "  OTA input noise (.noise): " + ", ".join(
               f"{x:g} Hz {math.sqrt(np.interp(x, f, psd)) * 1e9:.0f}" for x in (100, 1e3, 1e4, 1e5, 1e6))
           + " nV/rtHz",
           f"  injected: white {math.sqrt(sw) * 1e9:.0f} nV/rtHz (highest level 0.3-10 MHz) + flicker "
           f"1/f^{alpha:.2f}, corner {corner / 1e3:.0f} kHz, within {100 * dev:.0f} % of .noise from "
           f"10 Hz to 30 kHz (trnoise NA {na:.3g} V, NAMP {namp:.3g} V)",
           f"  kT/C per half period: electrode {math.sqrt(KT * (cx * 1e-12 + CPIN)) * 1e18:.0f} aC, "
           f"COMP/GAIN caps {math.sqrt(KT * (cc + cf)) * 1e18:.0f} aC"]
    return dict(rng=rng, gain=gain, comp=comp, cx=cx, k=k, ex=ex, txt=txt, src=src)


def sources(src, on, seed, ncyc, T=1 / FCLK):
    """Noise sources of one run (ncyc cycles after the 40 to settle): OTA input
    noise (trnoise; its sequence follows ngspice's .option seed) and kT/C steps
    on the electrode and the summing node drawn from numpy seed `seed`."""
    rnd = np.random.default_rng(seed)
    n_half = 2 * (ncyc + 40) + 2
    e = (f"VNOTA nvg2 ngate dc 0 trnoise({src['na']:.4g} {NT} {src['alpha']:.2f} {src['namp']:.4g})\n"
         if on else "VNOTA nvg2 ngate 0\n")
    e += pwl("VNX", "xg", "0", list(rnd.normal(0, src["sx"], n_half)) if on else [0.0] * 4, T)
    e += f"CINJ ns ninj {CINJ}\n"
    e += pwl("VINJ", "ninj", "0", list(rnd.normal(0, src["si"], n_half)) if on else [0.0] * 4, T)
    return e


def longrun(nd, p, on, ncyc):
    return sweep.run(nd, cx=p["cx"] * 1e-12, comp=p["comp"], gain=p["gain"], rng=p["rng"],
                     ncyc=ncyc + 40, skip=40, seed=1 if on else None, extra=p["ex"][on], xgnd="xg",
                     mode="noise" if on else "quiet")


def main():
    if len(sys.argv) < 2:
        sys.exit(__doc__)
    ncyc = int(sys.argv[2]) if len(sys.argv) > 2 else 8192
    os.makedirs(sweep.RUNS, exist_ok=True)
    dutinfo = sweep.dut(sys.argv[1])
    nd = noisy(sys.argv[1])
    T = 1 / FCLK
    check_nt((ncyc + 40.5) * T, T)
    with ThreadPoolExecutor(len(SETTINGS)) as ex:
        preps = list(ex.map(lambda st: prepare(dutinfo, nd, *st, ncyc), SETTINGS))
    jobs = [(p, on) for p in preps for on in (True, False)]
    with ThreadPoolExecutor(len(jobs)) as ex:
        res = list(ex.map(lambda j: longrun(nd, j[0], j[1], ncyc), jobs))
    bad, rows = 0, []
    for i, p in enumerate(preps):
        rn, rq = res[2 * i], res[2 * i + 1]
        print("\n" + "\n".join(p["txt"]))
        if rn["d"] is None or rq["d"] is None:
            print("  missing data  FAIL")
            bad += 1
            continue
        sn, sq = stats(rn["bits"], p["k"]), stats(rq["bits"], p["k"])
        print(f"  density {rn['d']:.4f} with noise, {rq['d']:.4f} without ({len(rn['bits'])} cycles)")
        print(f"  {'L':>6}{'reading [ms]':>13}{'noise on [fF rms]':>19}{'off':>8}{'windows':>9}")
        for L in sn:
            print(f"  {L:6}{L * T * 1e3:13.3f}{sn[L][0] * 1e3:19.2f}{sq[L][0] * 1e3:8.2f}{sn[L][1]:9}")
        rows.append((p, sn))
    print("\nresolution (1 sigma) of one reading, with noise:")
    for p, sn in rows:
        print(f"  RANGE {p['rng']} GAIN {p['gain']} (full scale {1 / p['k']:5.1f} pF): " +
              ", ".join(f"L = {L}: {sn[L][0] * 1e3:.1f} fF" for L in sn))
    sys.exit(1 if bad else 0)


if __name__ == "__main__":
    main()
