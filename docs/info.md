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

| Full scale (pF, after layout) | RANGE 0  | RANGE 1  | RANGE 2  | RANGE 3  |
|-------------------------------|----------|----------|----------|----------|
| `GAIN = 0`                    | **1.26** | 2.7      | 5.7      | 11.7     |
| `GAIN = 1`                    | **2.49** | **5.41** | **11.3** | **23.4** |
| `GAIN = 2`                    | 3.7      | 8.1      | 17.0     | 35       |
| `GAIN = 3`                    | **4.81** | 10.8     | 23       | **45.1** |

Bold values are simulated on the extracted layout; the others follow from
the `GAIN = 1` values with the (GAIN + 1) scaling.

A reading is the count of ones over a number of cycles; over 1024 cycles
one count is 1/1024 of full scale, from 1.2 fF (`RANGE = 0`, `GAIN = 0`)
to 44 fF (`RANGE = 3`, `GAIN = 3`).

Why it is sensitive: `COMP` cancels the untouched electrode's charge, so
only the difference shows up in the output, and `GAIN` and `RANGE` set how
many pF span the whole output range, from 1.3 pF to 45 pF. At `RANGE = 0`,
`GAIN = 0` a 0.5 pF touch moves a 1024-cycle count by about 400. The wide
settings take large touches, large electrodes and long wiring without
clipping: at `RANGE = 3` the `COMP` step is about 11 pF. Electrodes up to
72 pF were simulated.

Why it is stable: `VCM` comes from a resistor divider of `VDPWR`
(filtered by on-chip capacitors), so the density depends only on capacitor
ratios, not on the supply voltage, the temperature or the clock rate. The
price of the wide settings is that any error in the voltage at `S` is a
larger share of the smaller `VCM` (300 mV at `RANGE = 0`, 37 mV at
`RANGE = 3`): 1 mV changes the gain by 0.3 % at `RANGE = 0` and 2.7 % at
`RANGE = 3`. The OTA's own offset (σ 4.5 mV from mismatch, 12 % of `VCM`
at `RANGE = 3`) would spread the full scale by σ 16 % at `RANGE = 3`; the
chopper cancels it. The two halves of the divider (above and below the
`RANGE = 0` tap) use resistors of different widths, sized so that the tap
ratios are exact (VDPWR / 6, 12, 24, 48). What remains is the mismatch of
the divider itself, which sets the chip-to-chip spread of the gain:
σ 0.8 % at `RANGE = 3` and 0.5 % at `RANGE = 0` after layout (0.7 % and 0.5 %
before; Monte Carlo, below). That is
fixed per chip, and calibrating against a known touch removes it if
absolute pF matter.

OTA speed and `RANGE`: the OTA is a two-stage Miller amplifier. The
electrode loads the summing node, so the larger it is, the slower the OTA
settles: with the full compensation capacitor the loop bandwidth falls from
520 kHz with an 11 pF electrode to 155 kHz with 56 pF. At 250 kHz the
electrode is connected for 2 µs, and an incompletely settled `S` bends the
transfer curve (2nd harmonic at -50 dBc at `RANGE = 3`, `GAIN = 3`). The
Miller capacitor is therefore split: about 0.35 pF (20 x 8 µm) is always
in, and 0.6 pF (`CMB`, 20 x 15 µm) is switched in only at `RANGE` 0 and 1
(`RANGE[1] = 0`), where electrodes are small. At `RANGE` 2 and 3 its
switch opens and `CMB` floats on `OUT`, so it no longer loads the output.

The output stage is class A: a 2.6 µA PMOS current source pulls `OUT` up
against the NMOS. With the largest electrodes `OUT` has to rise by several
hundred mV in phi2. With 2.6 µA it slewed for most of the 2 µs and then did
not finish settling. After layout the routing capacitance raises the full
scale at `RANGE = 3`, `GAIN = 3` to 44–45 pF, so the sine test swings the
electrode up to 63 pF, and the bent transfer curve gave a 2nd harmonic of
-64 dBc and 9.8 bits (sinc², typical corner, first layout). At `RANGE` 2
and 3 two switched PMOS mirrors (`MP5B`, `MP7B`, enabled by `MS5`, `MS7`
on `RANGE[1]`) therefore add 1.4 µA to the first stage's tail and 1.4 µA
to the output pull-up. With them the typical corner gives 10.9 bits
(sinc², THD -68.9 dB) on the current layout. At ss_hh, 85 °C, 1.62 V the
full scale grows to 51 pF and the electrode swings up to 72 pF; there
THD is -61.5 dB and ENOB 9.8 bits (below). The mirrors are off at `RANGE`
0 and 1, where the supply current is unchanged.

At `RANGE` 2 and 3 the loop bandwidth with a 56 pF electrode is 640 kHz
(phase margin 84°), and at least 450 kHz over the process corners,
temperatures and supplies. The phase margin stays at 56° or more over the
same (lowest at `RANGE = 2` with an 11 pF electrode, 58° typical) and at
70° or more at `RANGE` 0 and 1. This comes from an AC analysis of the loop in
phi2 over all 315 combinations of corner and electrode.

Leakage: the switches that precharge the `COMP` and `GAIN` capacitors to
`VDPWR` are off in phi2 with about 1.7 V across them, and whatever they
leak lands on `S` like charge from the capacitors. At minimum length they
leaked about 20 nA at the fast corner and 85 °C, which moved the
untouched baseline by -0.15 of full scale at 250 kHz and by -0.5 at
62.5 kHz (leakage charge grows with the clock period). They are 0.5 µm
long, and the shift is gone at every clock rate.

Power: the modulator draws about 10 µA from `VDPWR` at 250 kHz at `RANGE`
0 and 1, and about 12.3 µA at `RANGE` 2 and 3 (typical process, 27 °C,
1.8 V):

| Block                                                      | Current     |
|------------------------------------------------------------|-------------|
| Bias reference (1.77 MΩ xhigh_po resistor) and PMOS mirror | 0.67 + 1.01 µA |
| OTA first stage (tail current)                             | 2.48 µA     |
| OTA second stage                                           | 2.56 µA     |
| `VCM` divider                                              | 1.74 µA     |
| Comparator inverter                                        | 0.24 µA     |
| Switching (electrode, `COMP` and `GAIN` capacitors) and logic | about 1.4 µA |
| **Total**                                                  | **10.1 µA** |
| `RANGE` 2 and 3 only: OTA boost (`MP5B` + `MP7B`)          | + 1.39 + 1.43 µA |
| **Total at `RANGE` 2 and 3**                               | **12.3 µA** |

The bias current is set by a resistor and follows the supply: over the
process corners, -40 to 85 °C and 1.62 to 1.98 V the total stays within
6.8 to 15.1 µA at `RANGE` 0 and 1 and 7.9 to 18.5 µA at `RANGE` 2 and 3,
mostly from the supply: at the typical corner and -40 °C it is 7.7 µA at
1.62 V and 11.2 µA at 1.98 V (`RANGE = 0`), 9.2 and 13.5 µA (`RANGE = 3`).

`EN = 0` stops the clock, grounds the electrode, powers down the OTA, bias
and divider, and holds `BIT` low.

All unused digital outputs are tied low with `conb_1` cells.

### Simulated performance

The electrode is modelled as `Cx` behind the 500 Ω pin path, with 1 pF of
pin capacitance on the chip side. That 1 pF counts towards the baseline
that `COMP` cancels. `clk` = 250 kHz, typical process, 27 °C, 1.8 V,
200 cycles per point unless noted.

Transfer after layout (extracted wire resistance and capacitance),
`GAIN = 1`, `RANGE = 0`, `COMP = 10`:

| Electrode `Cx` | Density |
|----------------|---------|
| 10.35 pF       | 0.150   |
| 10.73 pF       | 0.300   |
| 11.24 pF       | 0.500   |
| 11.74 pF       | 0.700   |
| 12.12 pF       | 0.856   |

Readout after layout (`sweep.py read`): what a counter on `uo_out[0]`
reads in 1024 cycles, converted back to pF with a two-point calibration
on the smallest and largest electrode of each group, as a user would with
two known capacitors:

| `RANGE` | `GAIN` | `COMP` | Electrodes        | Counts per pF | One count | Read back, error |
|---------|--------|--------|-------------------|---------------|-----------|------------------|
| 3       | 3      | 1      | 15–17, 35–37 pF   | 22.0–23.0     | 44.4 fF   | ≤ 0.02 pF        |
| 2       | 1      | 2      | 15, 16, 17 pF     | 90            | 11.1 fF   | < 0.005 pF       |
| 3       | 1      | 2      | 35, 36, 37 pF     | 44            | 22.7 fF   | < 0.005 pF       |

Before layout the same test gives 26.0, 106 and 52 counts per pF (38.5,
9.4 and 19.2 fF per count), and every electrode reads back within 0.01 pF.
Routing capacitance makes the extracted layout 13 to 15 % less sensitive.

One setting (`RANGE = 3`, `GAIN = 3`) covers 15 to 37 pF without
recalibrating `COMP`; a finer setting per group gives 2 to 4 times the
counts per pF.

|                                                          | Schematic          | After layout          |
|----------------------------------------------------------|--------------------|-----------------------|
| Full scale, `GAIN = 1`, `RANGE` = 0 / 1 / 2 / 3          | 2.12 / 4.57 / 9.66 / 20.0 pF | 2.49 / 5.41 / 11.3 / 23.4 pF |
| Full scale, `GAIN = 3`, `RANGE = 3` (widest)             | 39.1 pF            | 45.1 pF               |
| One count of a 1024-cycle reading, `RANGE = 0`, `GAIN` = 0 / 1 / 3 | 1.0 / 2.1 / 4.1 fF | 1.2 / 2.4 / 4.7 fF |
| Deviation from a straight line, 15–85 % of full scale, every `RANGE` (static) | ≤ 0.4 % | ≤ 0.4 % |
| One `COMP` step at `RANGE = 0` (x M at other settings)   | 1.05 pF            | 1.18 pF               |
| Full scale over MOS corners, -40 to 85 °C, 1.62 to 1.98 V, `RANGE` 0 / 3 | 2.05–2.11 / 19.3–19.8 pF | 2.42–2.58 / 22.8–24.3 pF |
| Baseline shift over the same, `COMP` fixed, `RANGE` 0 / 3 | 0.02 / 0.006 of full scale (40 fF / 0.12 pF) | 0.02 / 0.006 of full scale (48 fF / 0.14 pF) |
| Full scale over MIM capacitor corners (±11 %), `RANGE` 0 / 3 | 1.82–2.42 / 17.1–22.8 pF | 2.16–2.86 / 20.3–26.9 pF |
| `COMP` needed, all corners: 10.4 pF at `RANGE = 0` / 26 pF at `RANGE = 3` | 9–12 / 2 | 9–11 / 2 |
| Full scale, random mismatch (Monte Carlo σ), `RANGE` 0 / 3 | 0.5 / 0.7 % (30 samples) | 0.5 / 0.8 % (15 samples) |
| Baseline, random mismatch (σ), `RANGE` 0 / 3             | 52 fF / 0.15 pF | 47 fF / 0.09 pF |
| Supply current, 250 kHz, `RANGE` 0–1 / 2–3               | 10.2 / 12.3 µA (6.8–18.5 µA over corners) | 9.9–10.6 / 12.3 µA (6.6–18.6 µA over corners) |
| Supply current, `EN = 0`                                 | 0.2 nA | 1.8 nA |

Corners: 9 process corners (tt, ss, ff, sf, fs and the MIM / resistor
corners ll, hh, ss_hh, ff_ll), each at -40 °C / 1.98 V, 27 °C / 1.8 V,
85 °C / 1.62 V, -40 °C / 1.62 V and 85 °C / 1.98 V, with `COMP`
recalibrated per condition as in use; 45 of 45 pass at `RANGE = 0` and at
`RANGE = 3` (`GAIN = 1`). The MOS corners leave the full scale within one
count (3 %) of these 200-cycle points. The MIM capacitor corner moves
every on-chip capacitor against the fixed electrode: the full scale by
-14 / +15 % and the baseline by about one `COMP` code, which the
calibration absorbs. At `RANGE = 2`, `GAIN = 3` with a 10–12 pF electrode
(lowest phase margin), all 45 conditions read normally, full scale 16 to
23 pF (18.8 pF typical). After layout the same 45 conditions also all pass at
`RANGE = 0` and at `RANGE = 3`, with `COMP` at 9–11 and 2, a supply current of
6.6–15.1 µA at `RANGE = 0` and 8.0–18.6 µA at `RANGE = 3`, and the full scale
in the table above.

#### Resolution, ENOB, SFDR and THD (sine test)

`sim/dynamic.py` swings the electrode capacitance as a sine, ±0.45 of full
scale around the middle of the range (-0.9 dBFS), at 11.4 Hz. The record is
64 readings of 1024 cycles (16 independent runs of 4 readings each, every
one from power-up), with device noise on (injected as described under
"Noise" below). A least-squares fit at the known frequency gives the
fundamental and harmonics 2 to 10:

- SINAD: the sine against all errors (noise and distortion);
  ENOB = (SINAD - 1.76 dB) / 6.02 dB.
- SNR: the sine against what is left after removing the harmonics.
- THD: harmonics 2 to 10 against the sine.
- SFDR: the sine against the largest other line of the 64-point spectrum.

"Counter" is a plain count of ones over 1024 cycles. "sinc²" weights the
last 2048 bits 1, 2, ... 1024 ... 2, 1 (two cascaded counters) and also
gives one result every 1024 cycles; it removes most of the counter's own
rounding error and shows what the analog circuit can do.

Before layout, typical corner (tt, 27 °C, 1.8 V) unless marked; counter /
sinc² where there are two values:

| `RANGE` | `GAIN` | Full scale | Corner | ENOB [bits] | SINAD [dB] | THD [dB] | SFDR [dBc] | Error rms | Supply |
|---------|--------|------------|--------|-------------|------------|----------|------------|-----------|--------|
| 0       | 0      | 1.05 pF    | typical | 8.9 / 10.0 | 55.5 / 62.2 | -60.7 / -66.9 | 64.2 | 0.56 / 0.26 fF | 10.1 µA |
| 0       | 1      | 2.10 pF    | typical | 9.2 / 10.9 | 57.1 / 67.2 | -60.2 / -70.7 | 64.2 | 0.93 / 0.29 fF | 9.9 µA |
| 0       | 1      | 2.46 pF    | hh, 85 °C, 1.62 V | 9.1 / 11.3 | 56.4 / 69.5 | -60.9 / -73.1 | 64.5 | 1.21 / 0.27 fF | 7.8 µA |
| 2       | 3      | 19.3 pF    | typical | 9.3 / 11.3 | 57.8 / 69.9 | -63.0 / -73.7 | 65.3 | 7.9 / 2.0 fF | 12.4 µA |
| 3       | 3      | 39.5 pF    | typical | 9.4 / 11.2 | 58.5 / 69.3 | -62.3 / -72.7 | 67.6 | 14.9 / 4.3 fF | 12.1 µA |
| 3       | 3      | 44.1 pF    | ss_hh, 85 °C, 1.62 V | 9.4 / 10.9 | 58.2 / 67.1 | -66.3 / -68.1 | 65.3 | 16.9 / 6.1 fF | 9.5 µA |

After layout (flat extraction: wire resistance and capacitance of every
net, inside the block too):

| `RANGE` | `GAIN` | Full scale | Corner | ENOB [bits] | SINAD [dB] | THD [dB] | SFDR [dBc] | Error rms | Supply |
|---------|--------|------------|--------|-------------|------------|----------|------------|-----------|--------|
| 0       | 1      | 2.52 pF    | typical | 9.5 / 11.0 | 59.1 / 68.1 | -65.1 / -71.5 | 67.9 | 0.90 / 0.32 fF | 10.1 µA |
| 3       | 3      | 44.1 pF    | typical | 9.2 / 10.9 | 56.9 / 67.1 | -60.2 / -68.9 | 66.4 | 19.5 / 6.0 fF | 12.4 µA |
| 3       | 3      | 51.2 pF    | ss_hh, 85 °C, 1.62 V | 9.0 / 9.8 | 55.8 / 61.0 | -58.5 / -61.5 | 61.3 | 27 / 14.7 fF | 9.7 µA |

What limits the result:

- Counter: its own rounding. An ideal first-order modulator read by a
  1024-cycle counter gives SINAD 56 dB, 9.0 bits; device noise dithers the
  rounding slightly. The harmonics are below what 64 counter readings can
  resolve (about -63 dB).
- sinc²: device noise (SNR 67 to 72 dB; 62 dB at `GAIN = 0`, where the
  same noise is a larger part of the smaller full scale). The harmonics
  stay at -72 dBc or below before layout. After layout the largest
  electrodes settle less completely: THD -69 dB at `RANGE = 3`, `GAIN = 3`
  (typical), and at ss_hh, 85 °C, 1.62 V, where the full scale is 51 pF and
  the electrode swings from 26 to 72 pF, the OTA does not quite settle with
  the largest electrode (2nd harmonic -61 dBc, THD -61.5 dB, 9.8 bits;
  -70 / -80 dBc and 10.9 bits before layout, at 44 pF). Every ohm in series
  with the electrode adds to this: the extracted path from `ua[0]` to the
  switches is about 52 Ω (on top of the 500 Ω pin path), and with none of
  it the slow corner bends about 0.1 count less at 72 pF. Without the OTA
  boost of `RANGE` 2 and 3 the typical corner gave a 2nd harmonic of
  -64 dBc and 9.8 bits (first layout).
- Extraction: results for the first layout (a separate capacitor block
  beside the circuit) came from a hierarchical extraction that left out
  the wire resistance inside the block and gave 10.1 bits at the slow
  corner. Extracted flat like the current layout, the first layout bends
  the same at 72 pF (charge balance at ss_hh: -1.34 against -1.35 counts
  from a straight line), so the difference is the extraction, not the
  layout.
- 64 readings give each number to about ±1 dB.

#### Noise of a static reading

`sim/noise.py` holds the electrode still and reads it many times over
8192 cycles (before layout, typical corner, device noise as in the sine
test). The spread of the readings, 1 σ in fF:

| `RANGE` | `GAIN` | Full scale | 64 cycles (0.26 ms) | 256 cycles (1 ms) | 1024 cycles (4.1 ms) |
|---------|--------|------------|---------------------|-------------------|----------------------|
| 0       | 0      | 1.05 pF    | 4.8 fF              | 2.0 fF            | 0.5 fF               |
| 0       | 1      | 2.10 pF    | 14.5 fF             | 2.9 fF            | 1.1 fF               |
| 3       | 1      | 19.7 pF    | 72 fF               | 23 fF             | 9.7 fF               |
| 3       | 3      | 39.5 pF    | 281 fF              | 57 fF             | 19 fF                |

With a still electrode the bit pattern nearly repeats, so the spread is
mostly the counter's own rounding (one count is the full scale divided by
the number of cycles). The same runs without device noise give the same
spread except at `RANGE = 0`, `GAIN = 1` (2.0 and 0.85 fF at 256 and 1024
cycles) and at `RANGE = 3`, `GAIN = 1` with 64 cycles (47 fF).

#### Simulation notes

All runs use the PDK models unchanged, with `reltol = 1e-4`. At the default
`1e-3`, a fast clock edge can move the lower xhigh_po divider in one time
step onto a second solution of the resistor model, which exists only above
about 43 V per segment (`sim/sweep.py` explains). So `sim/sweep.py` checks
every run: a supply draw outside 1–300 µA means the run has left the
physical solution, and `sweep.py` repeats it at `1e-5`, starting from a
computed operating point instead of all-zero initial conditions, and lists
it in its output. A run can also land on that solution in its very first
time step, before `EN` rises: one did (fast corner, 27 °C, 125 kHz), with
the disabled divider at -1.9 kV and the supply at 2.3 mA, and the same at
`1e-5`; from an operating point it reads normally. None of the runs behind
the results in this document needed the rerun.

Clock rate: with `COMP` calibrated once at 250 kHz, the density of a
4 pF and a 30 pF electrode is the same within one step (0.006)
from 62.5 to 250 kHz, and so is the gain. At 500 kHz (not supported) the
30 pF electrode no longer settles: its density drops by 0.06 and the gain
by 2.5 % (schematic). After layout, from 62.5 to 250 kHz the 4 pF
electrode stays within one step (0.006) and the 30 pF electrode within
two (0.012, about 30 fF), the gain within 0.400–0.413 per pF; at 500 kHz
the 30 pF electrode reads 0.063 lower than at 250 kHz. Each 200-cycle
point counts the last 160 cycles, so one step is 1/160.

## How to test

The demo board's RP2040 can supply `clk` and count the bits.

1. Connect a touch electrode to `ua[0]`. A copper pad of about 1 cm²
   works; cover it with tape or solder mask.
2. Run `clk` at 250 kHz. Slower works the same (62.5 to 250 kHz was
   simulated); faster leaves the OTA too little time with large
   electrodes.
3. Set `EN = 1` (`ui_in[0]`), `GAIN = 1` (`ui_in[7:6] = 01`) and pick
   `RANGE` (`uio_in[1:0]`) for the size of the touch: `RANGE = 0` (about
   2.5 pF full scale) for a finger through an overlay, `RANGE = 2` or `3`
   (11 or 23 pF) for bare electrodes, large touches, or long wiring. The
   uio pins are inputs (`uio_oe` is tied low inside the macro). Use
   `GAIN = 0` for the highest sensitivity at a given `RANGE` once the
   baseline is calibrated, `GAIN = 3` for the widest span (up to 45 pF).
4. Measure the density: count the ones on `uo_out[0]` over N clock cycles,
   sampling on the rising edge of `clk` (`BIT` changes after the falling
   edge), and divide by N. Make N even, so that the chopper's `clk` / 2
   tone cancels. N = 1024 gives 244 readings per second at 250 kHz. For
   1.5 to 2 more bits at the same rate, filter with sinc² instead of
   counting: two accumulators in cascade over the last 2048 bits (see the
   sine test above).
5. Calibrate `COMP` (`ui_in[5:1]`) with nothing touching the electrode:
   each step up lowers the density by about 1/(GAIN + 1) of full scale.
   Pick the code that puts the untouched density at about 0.1–0.3, which
   leaves the rest of the range for touches. A binary search takes five
   measurements.
6. Track a slow-moving baseline of the density, and report a touch when it
   rises above the baseline by a threshold. At `GAIN = 1`, 0.05 is about
   0.12 pF at `RANGE = 0` and 1.1 pF at `RANGE = 3`.

With N cycles the counter resolves 1/N of full scale. At 250 kHz a 10 ms
window is 2500 cycles: 1 fF at `GAIN = 1`, `RANGE = 0` and 18 fF at the
widest setting, from the counter's rounding alone; see the noise table for
what device noise adds.

`RANGE` can change while the modulator runs. Switching from `RANGE = 3`
to `1` and back (which also connects and disconnects `CMB` and turns the
OTA boost off and on) with a 7 pF electrode, `GAIN = 3`, the density
reaches its new value (0.20, 0.875, 0.20) within 8 cycles each way, with
no lock-up; discard the first reading after a change.

If the density reads 1.0 for every `COMP` code, the electrode, its wiring
and the pin together exceed what `COMP` can cancel at this `RANGE` (about
37 pF x M); raise `RANGE`. If a touch drives the density to 1.0, raise
`GAIN` or `RANGE`.

## External hardware

- Touch electrode: a copper pad or any conductive surface, wired to `ua[0]`.
- A clock source and a counter for `uo_out[0]`; the demo board's RP2040 can
  do both.
