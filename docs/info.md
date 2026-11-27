## How it works

This is the analog front-end of a self-capacitance touch sensor: a
first-order switched-capacitor sigma-delta (charge-balance) modulator that
measures the capacitance of the electrode on `ua[0]` and outputs a 1-bit
stream on `uo_out[0]`, one bit per `clk` cycle. The fraction of ones in the
stream (its density) rises with the electrode capacitance.

```
            phi1    phi2
  ua[0] ---+--/--+  +--/--+------------------+--| CINT |--+
 electrode |     |  |     |                  |            |
   (Cx)   ===   GND |     |       S (summing node)        |
           |        |     +-------------- (-)\            |
          GND       |     |                   OTA >-------+-- OUT --> comparator --> DFF --> BIT
                    |     |        VCM --- (+)/                                     (uo_out[0])
                    |     |     (VDPWR / N, N = 6, 12, 24, 48 by RANGE)
   VDPWR --/--+-----|--/--+  compensation CC = COMP x 0.2 pF, dumped when phi2 & COMP
         phi1 |     |
             === CC |
   VDPWR --/--+--------/--+  feedback CF = (GAIN + 1) x 0.2 pF, dumped when phi2 & BIT
         phi1 |
             === CF
```

Every clock cycle has two phases, generated on chip with a non-overlapping
clock:

- **phi1** (`clk` low): the electrode is grounded; the compensation and
  feedback capacitors are charged to `VDPWR`.
- **phi2** (`clk` high): the electrode is connected to the summing node `S`,
  which an OTA holds at `VCM = VDPWR / N`, so it takes a charge
  `Cx * VCM` from it. At the same time the selected compensation capacitors
  `CC` return `CC * (VDPWR - VCM)`, and, if the previous output bit was 1,
  the feedback capacitor `CF` adds `CF * (VDPWR - VCM)`.

The OTA integrates whatever charge is left over on `CINT`. A comparator and
flip-flop sample the integrator at the falling edge of `clk` and set `BIT`,
which decides whether feedback is applied in the next cycle. The loop keeps
the charge in balance on average, so the density of ones is

    D = (Cx * VCM - CC * (VDPWR - VCM)) / (CF * (VDPWR - VCM)),   clipped to 0 .. 1

The OTA is chopped. A flip-flop toggles `CH` at the start of every phi1,
after the comparator has decided, and switches swap the OTA's two inputs
(`S` and `VCM`), the diode side of its current mirror and the output that
drives its second stage. The input pair and the mirror, and with them the
OTA's offset and its low-frequency (1/f) noise, therefore change sign from
one cycle to the next. The charge the electrode moves is linear in the
voltage at `S`, so the offset cancels over every two cycles. The chopper
leaves a small tone at `clk` / 2 in the bit stream: count over an even
number of cycles.

`RANGE` (`uio_in[1:0]`) picks `N` = 6, 12, 24 or 48: `VCM` comes from one
of four taps on the same resistor divider. With `VCM = VDPWR / N` each
0.2 pF of `CC` cancels `M` pF of electrode, where `M = (N - 1) / 5` = 1, 2.2,
4.6 or 9.4, so ideally

    D = (Cx / (M x 1 pF) - COMP) / (GAIN + 1)

A lower `VCM` makes the electrode move less charge per pF while the
on-chip capacitors move almost the same charge, so the full scale and the
`COMP` step both grow by `M`. After layout, routing capacitance on the
switched nodes makes one `COMP` step about M x 1.2 pF and the full scale
about (GAIN + 1) x M x 1.2 pF:

| Full scale (pF, after layout) | RANGE 0 | RANGE 1 | RANGE 2 | RANGE 3 |
|-------------------------------|---------|---------|---------|---------|
| `GAIN = 0`                    | 1.3     | 2.8     | 6       | 12      |
| `GAIN = 1`                    | **2.5** | **5.7** | **12**  | **25**  |
| `GAIN = 2`                    | 3.8     | 8.5     | 18      | 37      |
| `GAIN = 3`                    | 5       | 11      | 24      | **48**  |

Bold values are simulated on the extracted layout; the others follow from
them with the (GAIN + 1) scaling, which the GAIN = 0 / 3 measurements at
RANGE 0 confirm.

Why it is sensitive: `COMP` cancels the untouched electrode's charge, so
only the difference shows up in the output, and `GAIN` and `RANGE` set how
many pF span the whole output range, from 1.3 pF to 48 pF. A touch of
0.5 pF moves the density by about 40 % of full scale at `GAIN = 0`,
`RANGE = 0`. The wide settings take large touches, large electrodes and
long wiring without clipping: at `RANGE = 3` the `COMP` step is about
11 pF. Electrodes up to 54 pF were simulated; larger ones slow the OTA's
settling and were not checked.

Why it is stable: `VCM` comes from a resistor divider of `VDPWR`
(filtered by on-chip capacitors), so the density depends only on capacitor
ratios, not on the supply voltage, the temperature or the clock rate. The
price of the wide settings is that any error in the voltage at `S` is a
larger share of the smaller `VCM` (300 mV at `RANGE = 0`, 37 mV at
`RANGE = 3`): 1 mV changes the gain by 0.3 % at `RANGE = 0` and 2.7 % at
`RANGE = 3`. The OTA's own offset (σ 4.5 mV from mismatch, 12 % of `VCM`
at `RANGE = 3`) spread the full scale by σ 15.7 % at `RANGE = 3` before
the chopper; the chopper cancels it. What remains is the mismatch of the
divider tap itself (σ 1.9 mV at `RANGE = 3`), which sets the chip-to-chip
spread of the gain: σ 5 % at `RANGE = 3`, 2.5 % at `RANGE = 0` (Monte
Carlo, below). That is fixed per chip, and calibrating against a known
touch removes it if absolute pF matter.

`EN = 0` stops the clock, grounds the electrode, powers down the OTA, bias
and divider, and holds `BIT` low.

All unused digital outputs are tied low with `conb_1` cells.

### Simulated performance

The electrode is modelled as `Cx` behind the 500 Ω pin path, with 1 pF of
pin capacitance on the chip side. That 1 pF counts towards the baseline
that `COMP` cancels. `clk` = 1 MHz, typical process, 27 °C, 1.8 V,
200 cycles per point.

Transfer after layout (extracted wire resistance and capacitance),
`GAIN = 1`, `RANGE = 0`, `COMP = 9`:

| Electrode `Cx` | Density |
|----------------|---------|
| 9.77 pF        | 0.16    |
| 10.15 pF       | 0.31    |
| 10.65 pF       | 0.50    |
| 11.16 pF       | 0.70    |
| 11.54 pF       | 0.85    |

Readout of six electrodes (`sim/sweep.py NETLIST read`): the count of ones
in 1024 cycles, as a counter on `uo_out[0]` reads it. "pF read" converts
each count back with a straight line through the smallest and largest
electrode of the group, as a two-capacitor calibration would. Device noise
is off here, so the counts are exact to about one count; see the noise
results below for the spread from reading to reading.

| Setting (`RANGE`, `GAIN`, `COMP`) | `Cx` | Count, after layout | pF read | Count, schematic | pF read |
|-----------------------------------|------|------|-------|------|-------|
| 3, 3, 1: one setting for all six  | 15 pF | 86  | 15.00 | 144 | 15.00 |
|                                   | 16 pF | 108 | 16.00 | 169 | 16.01 |
|                                   | 17 pF | 131 | 17.04 | 195 | 17.06 |
|                                   | 35 pF | 528 | 35.01 | 641 | 35.06 |
|                                   | 36 pF | 551 | 36.05 | 665 | 36.03 |
|                                   | 37 pF | 572 | 37.00 | 689 | 37.00 |
| 2, 1, 2                           | 15 pF | 410 | 15.00 | 622 | 15.00 |
|                                   | 16 pF | 497 | 16.01 | 724 | 16.00 |
|                                   | 17 pF | 583 | 17.00 | 826 | 17.00 |
| 3, 1, 2                           | 35 pF | 537 | 35.00 | 767 | 35.00 |
|                                   | 36 pF | 577 | 35.99 | 815 | 36.00 |
|                                   | 37 pF | 618 | 37.00 | 863 | 37.00 |

After layout, 1 pF moves the count by 22, 86 and 41 counts in the three
settings (24, 102 and 48 in the schematic). Layout capacitance on the
switched nodes makes the full scale about 15 % wider, so the same
electrode reads lower.

|                                                          | Schematic          | After layout          |
|----------------------------------------------------------|--------------------|-----------------------|
| Full scale, `GAIN = 1`, `RANGE` = 0 / 1 / 2 / 3          | 2.2 / 4.8 / 10.3 / 21 pF | 2.5 / 5.7 / 12.0 / 25 pF |
| Full scale, `GAIN = 3`, `RANGE = 3` (widest)             | 43 pF              | 48 pF                 |
| Sensitivity at `RANGE = 0`, `GAIN` = 0 / 1 / 3 (FS per pF) | 0.90 / 0.45 / 0.23 | 0.78 / 0.39 / 0.20  |
| Deviation from a straight line, 15–85 % of full scale, every `RANGE` | ≤ 0.2 % | ≤ 0.3 %            |
| One `COMP` step at `RANGE = 0` (x M at other settings)   | 1.1 pF             | 1.16 pF               |
| Full scale over MOS corners, -40 to 85 °C, 1.62 to 1.98 V, `RANGE` 0 / 3 | 2.1–2.3 / 20.3–22.1 pF | 2.5–2.7 / 23.5–25.9 pF |
| Baseline shift over the same, `COMP` fixed, `RANGE` 0 / 3 | ±0.022 / ±0.019 FS (±0.05 / ±0.40 pF) | ±0.018 / ±0.010 FS (±0.05 / ±0.23 pF) |
| Full scale over MIM capacitor corners (±11 %), `RANGE` 0 / 3 | 1.9–2.6 / 17.9–24.3 pF | 2.2–3.0 / 21.5–27.9 pF |
| `COMP` needed, all corners: 10.4 pF at `RANGE = 0` / 26 pF at `RANGE = 3` | 9–11 / 2 | 8–10 / 1–2 |
| Full scale, random mismatch (Monte Carlo σ), `RANGE` 0 / 3 | 2.5 / 5.1 %      | 3.5 / 5.0 %           |
| Baseline, random mismatch (σ), `RANGE` 0 / 3             | 0.20 / 1.03 pF     | 0.19 / 0.93 pF        |
| `COMP` needed, random mismatch: 10.4 pF / 26 pF          | 9–10 / 2           | 9–10 / 1–2            |
| Noise of one reading (1σ), 1024 cycles, `GAIN = 1`, `RANGE` 0 / 3 | 1.1 / 9.7 fF | not simulated     |
| Supply current, 1 MHz clock (all corners)                | 42.5 µA (27–61)    | 43.6 µA (28–62)       |
| Supply current, `EN = 0`                                 | 0.2 nA             | 2.0 nA                |

All 45 process/temperature/supply conditions pass at `RANGE = 0` and at
`RANGE = 3`, before and after layout: after calibrating `COMP` the baseline
reads inside the window, and the gain stays within 0.30–0.60 of full scale
per pF x M. The capacitor corners move the on-chip capacitors against the
fixed electrode: they shift the baseline by up to two `COMP` codes, which
calibration takes care of, and the full scale by about ±11 %.

The low `VCM` of the wide settings does not hurt the loop: at `RANGE = 3`
(37 mV) the full scale varies by about ±5 % over the MOS corners,
temperature and supply.

Random mismatch (Monte Carlo, typical process, 27 °C, 1.8 V; 100 samples
before layout, 30 after): every sample passes at `RANGE = 0` and
`RANGE = 3`, each with its own `COMP`. Before the chopper, the same
schematic run gave σ 15.7 % at `RANGE = 3`, a baseline σ of 3.1 pF and
`COMP` codes from 1 to 3. A DC Monte Carlo of the divider puts the tap's
σ at 5.2 % of `VCM` at `RANGE = 3`, which accounts for the remaining 5 %.
At `RANGE = 0` the tap's σ is 1.5 %, and other mismatch makes up the rest
of the 2.5 %.

Noise (`sim/noise.py`, schematic). ngspice's transient analysis has no
device noise, so it is injected. The OTA's input-referred noise comes
from a `.noise` analysis of the circuit itself: the thermal and flicker
noise of every device, including the bias and the `VCM` divider. It is
fitted to white + 1/f noise and applied behind the chopper. kT/C noise is
added on the electrode and on the `COMP` / `GAIN` capacitors every half
period. Comparator, supply and clock noise are not included. Each setting
runs 8192 cycles at 1 MHz, once with noise and once without. A reading is
the count of ones over L cycles. Its spread (1σ), in fF:

| Setting (`RANGE`, `GAIN`) | Full scale | 64 cycles | 256 cycles | 1024 cycles | 1024 cycles, noise off |
|---------------------------|------------|-----------|------------|-------------|------------------------|
| 0, 0                      | 1.1 pF     | 8.5       | 2.0        | 0.4         | 0.4                    |
| 0, 1                      | 2.2 pF     | 14        | 3.2        | 1.1         | 1.1                    |
| 3, 1                      | 21 pF      | 146       | 30         | 9.7         | 8.3                    |
| 3, 3                      | 43 pF      | 154       | 71         | 16          | 11                     |

Up to 1024 cycles the spread is mostly the modulator's own quantization:
the noise-free run spreads about as much. The one case where noise adds
visibly is `RANGE = 3`, `GAIN = 3` at 1024 cycles. 8192 cycles hold only 8
independent 1024-cycle windows, so the 1024-cycle values are good to
about ±25 %, and the 256-cycle values (32 windows) to about ±13 %. At
`RANGE = 3` the white + 1/f fit follows the `.noise` spectrum within 28 %
from 10 Hz to 30 kHz (within 2 % at `RANGE = 0`).

All runs use the PDK models unchanged, with `reltol = 1e-4`. At the default
`1e-3`, 2 of the 90 post-layout corner runs (ff, -40 °C, 1.98 V) jumped in
one time step to a second solution of the xhigh_po equations, which exists
only above about 43 V per resistor segment (`sim/sweep.py` explains). At
`1e-4` one run did the same: before layout, hh, -40 °C, 1.62 V,
`RANGE = 3`, the divider went from 0.03 V to 44 V at the first feedback
edge and the supply current reversed. So `sim/sweep.py` checks every run.
A supply draw outside 5–300 µA means the run has left the physical
solution: `sweep.py` repeats it at `1e-5` and lists it in its output. Of
the 1543 cached runs, only that one needed a repeat. At `1e-5` it reads
D = 0.175 at 27.7 µA, in line with the neighbouring corners.

Clock rate: from 250 kHz to 1 MHz the gain stays within 0.39–0.40 /pF after
layout (`RANGE = 0`), for 4 pF and 30 pF electrodes. With a 30 pF electrode
the baseline drops by about 0.15 of full scale from 250 kHz to 1 MHz (0.11
before layout) because the OTA has less time to settle, so calibrate `COMP`
at the clock rate you use.
Electrodes up to 54 pF were simulated at `RANGE = 3`.

## How to test

The demo board's RP2040 can supply `clk` and count the bits.

1. Connect a touch electrode to `ua[0]`. A copper pad of about 1 cm²
   works; cover it with tape or solder mask.
2. Run `clk` at 500 kHz (up to 1 MHz; stay at or below 500 kHz if the
   electrode and its wiring exceed about 20 pF).
3. Set `EN = 1` (`ui_in[0]`), `GAIN = 1` (`ui_in[7:6] = 01`) and pick
   `RANGE` (`uio_in[1:0]`) for the size of the touch: `RANGE = 0` (about
   2.5 pF full scale) for a finger through an overlay, `RANGE = 2` or `3`
   (12 or 25 pF) for bare electrodes, large touches, or long wiring. The
   uio pins are inputs (`uio_oe` is tied low inside the macro). Use
   `GAIN = 0` for the highest sensitivity at a given `RANGE` once the
   baseline is calibrated, `GAIN = 3` for the widest span (up to 48 pF).
4. Measure the density: count the ones on `uo_out[0]` over N clock cycles,
   sampling on the rising edge of `clk` (`BIT` changes after the falling
   edge), and divide by N. Make N even, so that the chopper's `clk` / 2
   tone cancels.
5. Calibrate `COMP` (`ui_in[5:1]`) with nothing touching the electrode:
   each step up lowers the density by about 1/(GAIN + 1) of full scale. Pick the code
   that puts the untouched density at about 0.1–0.3, which leaves the rest
   of the range for touches. A binary search takes five measurements.
6. Track a slow-moving baseline of the density, and report a touch when it
   rises above the baseline by a threshold. At `GAIN = 1`, 0.05 is about
   0.12 pF at `RANGE = 0` and 1.2 pF at `RANGE = 3`.

With N cycles the density resolves 1/N of full scale. In simulation,
device noise adds little to that up to 1024 cycles, except at the widest
setting (see the noise table). At 500 kHz, a 10 ms window is 5000 cycles:
from quantization alone, that is 0.5 fF at `GAIN = 1`, `RANGE = 0` and
10 fF at the widest setting.

If the density reads 1.0 for every `COMP` code, the electrode, its wiring
and the pin together exceed what `COMP` can cancel at this `RANGE` (about
37 pF x M); raise `RANGE`. If a touch drives the density to 1.0, raise
`GAIN` or `RANGE`.

## External hardware

- Touch electrode: a copper pad or any conductive surface, wired to `ua[0]`.
- A clock source and a counter for `uo_out[0]`; the demo board's RP2040 can
  do both.
