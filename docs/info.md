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
                    |     |     (VDPWR / 6)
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
  which an OTA holds at `VCM = VDPWR / 6`, so it takes a charge
  `Cx * VCM` from it. At the same time the selected compensation capacitors
  `CC` return `CC * (VDPWR - VCM)`, and, if the previous output bit was 1,
  the feedback capacitor `CF` adds `CF * (VDPWR - VCM)`.

The OTA integrates whatever charge is left over on `CINT`. A comparator and
flip-flop sample the integrator at the falling edge of `clk` and set `BIT`,
which decides whether feedback is applied in the next cycle. The loop keeps
the charge in balance on average, so the density of ones is

    D = (Cx * VCM - CC * (VDPWR - VCM)) / (CF * (VDPWR - VCM)),   clipped to 0 .. 1

With `VCM = VDPWR / 6` each 0.2 pF of `CC` cancels 1 pF of electrode, so
ideally `D = (Cx / 1 pF - COMP) / (GAIN + 1)`. After layout, routing
capacitance on the switched nodes makes one `COMP` step about 1.2 pF and
the full scale about (GAIN + 1) x 1.2 pF.

Why it is sensitive: `COMP` cancels the untouched electrode's charge, so
only the difference shows up in the output, and `GAIN` sets how many pF
span the whole output range: about 1.3 pF at `GAIN = 0`, up to 4.9 pF at
`GAIN = 3`. A touch of 0.5 pF moves the density by about 20 % of full
scale at `GAIN = 1` and about 40 % at `GAIN = 0`.

Why it is stable: `VCM` comes from a resistor divider of `VDPWR` (with a
matching 1:5 capacitive divider for fast supply changes), so the density
depends only on capacitor ratios, not on the supply voltage, the
temperature or the clock rate.

`EN = 0` stops the clock, grounds the electrode, powers down the OTA, bias
and divider, and holds `BIT` low.

All unused digital outputs are tied low with `conb_1` cells.

### Simulated performance

The electrode is modelled as `Cx` behind the 500 Ω pin path, with 1 pF of
pin capacitance on the chip side. That 1 pF counts towards the baseline
that `COMP` cancels. `clk` = 1 MHz, typical process, 27 °C, 1.8 V,
200 cycles per point.

Transfer after layout (extracted parasitics), `GAIN = 1`, `COMP = 10`:

| Electrode `Cx` | Density |
|----------------|---------|
| 10.4 pF        | 0.16    |
| 10.7 pF        | 0.30    |
| 11.2 pF        | 0.49    |
| 11.7 pF        | 0.69    |
| 12.1 pF        | 0.84    |

|                                                         | Schematic       | After layout             |
|---------------------------------------------------------|-----------------|--------------------------|
| Sensitivity, `GAIN` = 0 / 1 / 3 (full scale per pF)     | 0.95 / 0.48 / 0.24 | 0.78 / 0.41 / 0.21    |
| Full scale at `GAIN = 1`                                | 2.1 pF          | 2.5 pF                   |
| Deviation from a straight line, 15–85 % of full scale  | 0.3 %           | 0.3 %                    |
| One `COMP` step                                         | 1.05 pF         | 1.2 pF                   |
| Electrode cancelled by `COMP = 10` (plus the 1 pF pin)  | 9.3 pF          | 10.0 pF                  |
| Gain over MOS corners, -40 to 85 °C, 1.62 to 1.98 V     | 0.46–0.49 /pF   | 0.40–0.44 /pF            |
| Baseline shift over the same, `COMP` fixed              | ±0.022 FS       | ±0.016 FS (±0.04 pF)     |
| Gain over MIM capacitor corners (±11 %)                 | 0.41–0.55 /pF   | 0.36–0.48 /pF            |
| `COMP` needed for a 10.4 pF electrode, all corners      | 9–12            | 9–11                     |
| Supply current, 1 MHz clock                             | 42 µA (29–59)   | 43 µA (28–60)            |
| Supply current, `EN = 0`                                | 0.2 nA          | 1 nA                     |

All 45 process/temperature/supply conditions pass before and after layout
(gain in range, baseline inside the window after calibrating `COMP`). The
capacitor corners move the on-chip capacitors against the fixed electrode,
which shifts the baseline by up to two `COMP` codes; calibration (below)
takes care of it.

Clock rate: from 250 kHz to 1 MHz the gain stays within 0.41–0.43 /pF after
layout, for 4 pF and 30 pF electrodes. With a 30 pF electrode the baseline
drops by about 0.1 of full scale at 1 MHz because the OTA has less time to
settle, so calibrate `COMP` at the clock rate you use.

## How to test

The demo board's RP2040 can supply `clk` and count the bits.

1. Connect a touch electrode to `ua[0]`. A copper pad of about 1 cm²
   works; cover it with tape or solder mask.
2. Run `clk` at 500 kHz (up to 1 MHz; stay at or below 500 kHz if the
   electrode and its wiring exceed about 20 pF).
3. Set `EN = 1` (`ui_in[0]`) and `GAIN = 1` (`ui_in[7:6] = 01`, about
   2.5 pF full scale). Use `GAIN = 0` for the highest sensitivity once the
   baseline is calibrated.
4. Measure the density: count the ones on `uo_out[0]` over N clock cycles,
   sampling on the rising edge of `clk` (`BIT` changes after the falling
   edge), and divide by N.
5. Calibrate `COMP` (`ui_in[5:1]`) with nothing touching the electrode:
   each step up lowers the density by about 1/(GAIN + 1) of full scale. Pick the code
   that puts the untouched density at about 0.1–0.3, which leaves the rest
   of the range for touches. A binary search takes five measurements.
6. Track a slow-moving baseline of the density, and report a touch when it
   rises above the baseline by a threshold. At `GAIN = 1`, 0.05 is about
   0.12 pF.

With N cycles the density resolves 1/N of full scale (quantization only;
device noise was not simulated). At 500 kHz, a 10 ms window is 5000 cycles,
or 0.5 fF at `GAIN = 1`.

If the density reads 1.0 for every `COMP` code, the electrode, its wiring
and the pin together exceed about 30 pF; use a smaller electrode.

## External hardware

- Touch electrode: a copper pad or any conductive surface, wired to `ua[0]`.
- A clock source and a counter for `uo_out[0]`; the demo board's RP2040 can
  do both.
