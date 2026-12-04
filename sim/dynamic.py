#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
"""Dynamic test: SINAD, ENOB, THD and SFDR with a sinusoidal electrode capacitance.

  python3 dynamic.py NETLIST RANGE GAIN [M] [R] [noise|quiet] [CORNER,TEMP,VDD[,FCLK]]

The electrode swings C(t) = Cmid + A sin(2 pi fin t) around the middle of the
range (density 0.5) with A = 0.45 of full scale (-0.9 dBFS; D from 0.05 to
0.95). A reading is the count of ones over L = 1024 cycles, as a counter on
uo_out[0] reads it (a sinc1 decimator), so the output rate is fclk / 1024
(244 per second at 250 kHz). M readings (default 64) hold J = 3 periods of
the sine (coherent: fin = J / (M L T), 11.4 Hz at 250 kHz).

The time-varying capacitor is a fixed capacitor C1 whose far plate is driven
to (1 - k(t)) times the electrode voltage, so it holds the charge
k(t) C1 V: a physical capacitance k(t) C1, current d(k C1 V)/dt.

The record runs as M / R independent segments of R readings (default 4) in
parallel. Each segment starts from power-up, discards 40 cycles, and carries
the sine on at its own place in time; no reading straddles two segments.
Device noise (default on) is the injection of noise.py: the OTA input noise
from a .noise analysis of the circuit, kT/C on the electrode and on the
COMP / GAIN capacitors, with independent random sequences in every segment.
CORNER,TEMP,VDD (default tt,27,1.8) runs the calibration and the test at a
process corner, temperature and supply; the .noise analysis and kT/C stay
at tt, 27 C. FCLK (default 250e3) sets the clock; fin scales with it.

Results, for the counter (sinc1) and for sinc2 / sinc3 decimators of the same
bitstream at the same output rate (these lose L - 1 or 2 (L - 1) cycles at each
segment start, so they have fewer, non-uniform readings):
  least-squares fit of DC + harmonics 1..10 at the known frequency;
  SINAD = fundamental / everything else, SNR = fundamental / residual after
  the harmonics, THD = harmonics 2..10 / fundamental,
  ENOB = (SINAD - 1.76 dB) / 6.02 dB, also referred to a full-scale input;
  SFDR = fundamental / largest other bin of the M-point FFT (sinc1 only).
The counter's sinc1 response is down 0.03 dB at fin and 2.7 dB at the 9th
harmonic; the harmonics are reported as read, not corrected.
"""
import json
import math
import os
import sys
from concurrent.futures import ThreadPoolExecutor

import numpy as np

import noise
import sweep

L = 1024
J = 3
SKIP = 40
HARM = 10
AMP = 0.45
BASE = {0: 10.4, 1: 10.4, 2: 26.0, 3: 26.0}       # baseline electrode [pF] per RANGE


def lsq(t, y, f, nh=HARM):
    """Fit DC + harmonics 1..nh at frequency f; returns amplitudes [nh], residual."""
    w = 2 * math.pi * f * t
    cols = [np.ones_like(t)]
    for h in range(1, nh + 1):
        cols += [np.sin(h * w), np.cos(h * w)]
    a = np.column_stack(cols)
    coef, *_ = np.linalg.lstsq(a, y, rcond=None)
    amp = np.hypot(coef[1::2], coef[2::2])
    return amp, y - a @ coef, a.shape[1]


def metrics(t, y, f, k):
    """y in density (full scale = 1, amplitude full scale 0.5); k in full scale per pF."""
    n = len(y)
    amp, res, npar = lsq(t, y, f)
    a1, res1, n1 = lsq(t, y, f, nh=1)
    ps = a1[0] ** 2 / 2
    nad = (res1 ** 2).sum() / (n - n1)          # noise + distortion (all but DC and fundamental)
    nse = (res ** 2).sum() / (n - npar)         # noise only (harmonics 2..10 removed)
    sinad = 10 * math.log10(ps / nad)
    snr = 10 * math.log10(ps / nse)
    thd = 10 * math.log10((amp[1:] ** 2).sum() / amp[0] ** 2)
    enob = (sinad - 1.76) / 6.02
    enob_fs = (sinad + 20 * math.log10(0.5 / a1[0]) - 1.76) / 6.02
    hd = [20 * math.log10(x / amp[0]) for x in amp[1:]]
    return dict(n=n, a1=a1[0], sinad=sinad, snr=snr, thd=thd, enob=enob, enob_fs=enob_fs,
                rms_ff=math.sqrt(nad) / k * 1e3, hd=hd)


def sfdr(y, m):
    p = np.abs(np.fft.rfft(y - y.mean())) ** 2
    others = [p[i] for i in range(1, m // 2 + 1) if i != J]
    ib = 1 + int(np.argmax([p[i] if i != J else -1 for i in range(1, m // 2 + 1)]))
    return 10 * math.log10(p[J] / max(others)), ib


def sincn(bits, order):
    """Outputs of a sinc^order filter decimated by L within one segment, and
    their centre (in cycles from the segment's first kept cycle)."""
    w = np.ones(L)
    for _ in range(order - 1):
        w = np.convolve(w, np.ones(L))
    w /= w.sum()
    b = np.asarray(bits, float)
    out, ctr = [], []
    for s in range(0, len(b) - len(w) + 1, L):
        out.append(float(np.dot(b[s:s + len(w)], w)))
        ctr.append(s + (len(w) - 1) / 2)
    return out, ctr


def main():
    if len(sys.argv) < 4:
        sys.exit(__doc__)
    netlist, rng, gain = sys.argv[1], int(sys.argv[2]), int(sys.argv[3])
    m = int(sys.argv[4]) if len(sys.argv) > 4 else 64
    r = int(sys.argv[5]) if len(sys.argv) > 5 else 4
    on = (sys.argv[6] if len(sys.argv) > 6 else "noise") == "noise"
    pvt = {}
    if len(sys.argv) > 7:
        c, tp, v, *f = sys.argv[7].split(",")
        pvt = dict(corner=c, temp=int(float(tp)) if float(tp).is_integer() else float(tp), vdd=float(v))
        if f:
            pvt["fclk"] = float(f[0])
    if m % r or m & (m - 1) or HARM * J >= m // 2:
        sys.exit("M must be a power of two, a multiple of R, and above 2 x 10 x J")
    T = 1 / pvt.get("fclk", noise.FCLK)
    fin = J / (m * L * T)
    os.makedirs(sweep.RUNS, exist_ok=True)
    dutinfo = sweep.dut(netlist)
    nd = noise.noisy(netlist)
    ncyc = r * L
    noise.check_nt((SKIP + ncyc + 0.5) * T, T)
    p = noise.prepare(dutinfo, nd, rng, gain, BASE[rng], ncyc, T, pvt)
    # middle of the range from the calibration point (cached 200-cycle run)
    da = sweep.run(dutinfo, cx=p["cx"] * 1e-12, comp=p["comp"], gain=gain, rng=rng, **pvt)["d"]
    cmid = p["cx"] + (0.5 - da) / p["k"]
    a = AMP / p["k"]                            # pF
    clo, c1 = cmid - a, 2 * a
    print("\n".join(p["txt"]))
    print(f"electrode {cmid:.3f} pF +- {a:.3f} pF (-0.9 dBFS), fin {fin:.4f} Hz, {m} readings of "
          f"{L} cycles in {m // r} segments, device noise {'on' if on else 'off'}"
          + (f", {pvt['corner']} {pvt['temp']} C {pvt['vdd']} V" if pvt else "")
          + (f", clock {1 / T / 1e3:g} kHz" if "fclk" in pvt else ""))

    def segment(j):
        toff = (j * r * L - SKIP) * T
        ex = noise.sources(p["src"], on, 5000 + 100 * j + 10 * rng + gain, ncyc, T)
        ex += (f"Cvar pad padv {c1:.6g}p\n"
               f"Bvar padv xg V = (v(pad) - v(xg)) * (0.5 - 0.5 * sin({2 * math.pi * fin:.12g} * "
               f"(time + {toff:.12g})))\n")
        return sweep.run(nd, cx=clo * 1e-12, comp=p["comp"], gain=gain, rng=rng, ncyc=SKIP + ncyc,
                         skip=SKIP, seed=j + 1, extra=ex, xgnd="xg",
                         mode=f"dyn{m}{'' if on else 'q'}", **pvt)

    jobs = int(os.environ.get("JOBS", "8"))
    with ThreadPoolExecutor(max_workers=jobs) as ex:
        segs = list(ex.map(segment, range(m // r)))
    if any(s["d"] is None or len(s.get("bits", [])) < ncyc for s in segs):
        sys.exit("FAIL: missing data in a segment")
    iav = np.mean([s["iavg"] for s in segs])
    rows = {}
    for order in (1, 2, 3):
        t, y = [], []
        for j, s in enumerate(segs):
            out, ctr = sincn(s["bits"][:ncyc], order)
            y += out
            t += [(j * ncyc + c) * T for c in ctr]
        rows[order] = metrics(np.array(t), np.array(y), fin, p["k"])
    y1 = np.array([sum(s["bits"][i * L:(i + 1) * L]) / L for s in segs for i in range(r)])
    sf, sfbin = sfdr(y1, m)
    print(f"supply {iav * 1e6:.2f} uA; sine amplitude read {rows[1]['a1']:.4f} of full scale "
          f"({20 * math.log10(rows[1]['a1'] / 0.5):.2f} dBFS)")
    print(f"{'decimator':>10}{'readings':>9}{'SINAD':>8}{'SNR':>8}{'THD':>8}{'ENOB':>7}"
          f"{'ENOB(FS)':>9}{'error rms':>11}")
    for order, x in rows.items():
        print(f"{'sinc' + str(order):>10}{x['n']:9}{x['sinad']:8.1f}{x['snr']:8.1f}{x['thd']:8.1f}"
              f"{x['enob']:7.2f}{x['enob_fs']:9.2f}{x['rms_ff']:9.2f}fF")
    print(f"SFDR (counter, {m}-point FFT): {sf:.1f} dBc (largest spur in bin {sfbin}; "
          f"harmonic bins {', '.join(str(h * J) for h in range(2, HARM + 1))})")
    print("harmonics 2..10 (counter) [dBc]: " + " ".join(f"{h:.1f}" for h in rows[1]["hd"]))
    out = os.path.join(sweep.RUNS, f"dynamic_{os.path.basename(netlist).split('.')[0]}_r{rng}_g{gain}"
                       f"_m{m}{'' if on else 'q'}"
                       + ("_" + "_".join(str(pvt[k]) for k in ("corner", "temp", "vdd")).replace("-", "m") if pvt else "")
                       + (f"_{pvt['fclk'] / 1e3:g}k" if "fclk" in pvt else "")
                       + ".json")
    with open(out, "w") as f:
        json.dump(dict(readings=y1.tolist(), fin=fin, k=p["k"], cmid=cmid, amp=a, metrics=rows,
                       sfdr=sf, iavg=iav), f, indent=1)
    print(f"readings: {out}")


if __name__ == "__main__":
    main()
