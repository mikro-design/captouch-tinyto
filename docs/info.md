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
| `GAIN = 1`                    | **2.5** | **5.6** | **12**  | **25**  |
| `GAIN = 2`                    | 3.8     | 8.4     | 18      | 37      |
| `GAIN = 3`                    | 5       | 11      | 24      | **49**  |

Bold values are simulated on the extracted layout; the others follow from
them with the (GAIN + 1) scaling, which the GAIN = 0 / 3 measurements at
RANGE 0 confirm.

Why it is sensitive: `COMP` cancels the untouched electrode's charge, so
only the difference shows up in the output, and `GAIN` and `RANGE` set how
many pF span the whole output range, from 1.3 pF to 49 pF. A touch of
0.5 pF moves the density by about 40 % of full scale at `GAIN = 0`,
`RANGE = 0`. The wide settings take large touches, large electrodes and
long wiring without clipping: at `RANGE = 3` the `COMP` step is about
11 pF. Electrodes up to 54 pF were simulated; larger ones slow the OTA's
settling and were not checked.

Why it is stable: `VCM` comes from a resistor divider of `VDPWR`
(filtered by on-chip capacitors), so the density depends only on capacitor
ratios, not on the supply voltage, the temperature or the clock rate. The
price of the wide settings is that the OTA's input offset is a larger share
of the smaller `VCM` (300 mV at `RANGE = 0`, 37 mV at `RANGE = 3`): a 3 mV
offset changes the gain by about 1 % at `RANGE = 0` and 8 % at
`RANGE = 3`. That is fixed per chip, and calibrating against a known touch
removes it if absolute pF matter.

`EN = 0` stops the clock, grounds the electrode, powers down the OTA, bias
and divider, and holds `BIT` low.

All unused digital outputs are tied low with `conb_1` cells.

### Simulated performance

The electrode is modelled as `Cx` behind the 500 Ω pin path, with 1 pF of
pin capacitance on the chip side. That 1 pF counts towards the baseline
that `COMP` cancels. `clk` = 1 MHz, typical process, 27 °C, 1.8 V,
200 cycles per point.

Transfer after layout (extracted parasitics), `GAIN = 1`, `RANGE = 0`,
`COMP = 9`:

| Electrode `Cx` | Density |
|----------------|---------|
| 9.8 pF         | 0.16    |
| 10.2 pF        | 0.31    |
| 10.7 pF        | 0.50    |
| 11.2 pF        | 0.71    |
| 11.6 pF        | 0.86    |

|                                                          | Schematic          | After layout          |
|----------------------------------------------------------|--------------------|-----------------------|
| Full scale, `GAIN = 1`, `RANGE` = 0 / 1 / 2 / 3          | 2.2 / 4.8 / 10.3 / 21 pF | 2.5 / 5.6 / 12.0 / 25 pF |
| Full scale, `GAIN = 3`, `RANGE = 3` (widest)             | 43 pF              | 49 pF                 |
| Sensitivity at `RANGE = 0`, `GAIN` = 0 / 1 / 3 (FS per pF) | 0.91 / 0.45 / 0.23 | 0.78 / 0.40 / 0.20  |
| Deviation from a straight line, 15–85 % of full scale, every `RANGE` | ≤ 0.2 % | ≤ 0.5 %            |
| One `COMP` step at `RANGE = 0` (x M at other settings)   | 1.1 pF             | 1.15 pF               |
| Full scale over MOS corners, -40 to 85 °C, 1.62 to 1.98 V, `RANGE` 0 / 3 | 2.1–2.3 / 20.3–22.1 pF | 2.4–2.6 / 23.5–25.1 pF |
| Baseline shift over the same, `COMP` fixed, `RANGE` 0 / 3 | ±0.026 / ±0.016 FS | ±0.019 / ±0.010 FS (±0.05 / ±0.23 pF) |
| Full scale over MIM capacitor corners (±11 %), `RANGE` 0 / 3 | 1.9–2.6 / 17.9–24.3 pF | 2.2–3.0 / 22.1–28.9 pF |
| `COMP` needed, all corners: 10.4 pF at `RANGE = 0` / 26 pF at `RANGE = 3` | 9–11 / 2 | 8–10 / 1–2 |
| Supply current, 1 MHz clock (all corners)                | 42.5 µA (27–60)    | 43.5 µA (28–62)       |
| Supply current, `EN = 0`                                 | 0.2 nA             | 1.1 nA                |

All 45 process/temperature/supply conditions pass at `RANGE = 0` and at
`RANGE = 3`, before and after layout: after calibrating `COMP` the baseline
reads inside the window, and the gain stays within 0.30–0.60 of full scale
per pF x M. The capacitor corners move the on-chip capacitors against the
fixed electrode: they shift the baseline by up to two `COMP` codes, which
calibration takes care of, and the full scale by about ±11 %.

The low `VCM` of the wide settings does not hurt the loop: at `RANGE = 3`
(37 mV) the full scale varies by about ±4 % over the MOS corners,
temperature and supply. Random mismatch (Monte Carlo) was not simulated;
see the offset note above for its effect on the gain.

The post-layout runs use the PDK's xhigh_po resistor model without the
voltage coefficient of its body resistance (`sim/sweep.py` explains why).
With the full model, 2 of the 90 corner conditions settled on an
unphysical solution, with the divider taps at up to 93 V. Every other run
gives identical results with either model.

Clock rate: from 250 kHz to 1 MHz the gain stays within 0.39–0.41 /pF after
layout (`RANGE = 0`), for 4 pF and 30 pF electrodes. With a 30 pF electrode
the baseline drops by about 0.1 of full scale at 1 MHz because the OTA has
less time to settle, so calibrate `COMP` at the clock rate you use.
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
   baseline is calibrated, `GAIN = 3` for the widest span (up to 49 pF).
4. Measure the density: count the ones on `uo_out[0]` over N clock cycles,
   sampling on the rising edge of `clk` (`BIT` changes after the falling
   edge), and divide by N.
5. Calibrate `COMP` (`ui_in[5:1]`) with nothing touching the electrode:
   each step up lowers the density by about 1/(GAIN + 1) of full scale. Pick the code
   that puts the untouched density at about 0.1–0.3, which leaves the rest
   of the range for touches. A binary search takes five measurements.
6. Track a slow-moving baseline of the density, and report a touch when it
   rises above the baseline by a threshold. At `GAIN = 1`, 0.05 is about
   0.12 pF at `RANGE = 0` and 1.2 pF at `RANGE = 3`.

With N cycles the density resolves 1/N of full scale (quantization only;
device noise was not simulated). At 500 kHz, a 10 ms window is 5000 cycles:
0.5 fF at `GAIN = 1`, `RANGE = 0`, and 10 fF at the widest setting.

If the density reads 1.0 for every `COMP` code, the electrode, its wiring
and the pin together exceed what `COMP` can cancel at this `RANGE` (about
37 pF x M); raise `RANGE`. If a touch drives the density to 1.0, raise
`GAIN` or `RANGE`.

## External hardware

- Touch electrode: a copper pad or any conductive surface, wired to `ua[0]`.
- A clock source and a counter for `uo_out[0]`; the demo board's RP2040 can
  do both.
