## How it works

This is the analog core of a self-capacitance touch sensor: a relaxation
oscillator whose timing capacitor is the touch electrode on `ua[0]`. A finger
near the electrode adds capacitance and lowers the output frequency.

```
           VDPWR                         uo_out[0] = OSC (f ~ 1/C)
             |                                  ^
        [I source]                              |
             |  charge (CHG_N = 0)         buf  |
             +------------+-----[Schmitt]---+---o---+
  ua[0] -----| electrode  |    X -> Y       |  NAND(EN, Y) = CHG_N
  (pad + C)  +------------+                 |
             |  discharge (CHG_N = 1)       |
        [I sink]                       EN = ui_in[0]
             |
            VGND
```

- A switched PMOS current source charges the electrode node `X`, and a matched
  NMOS sink discharges it. `X` ramps between the Schmitt trigger thresholds,
  roughly 0.45 V and 1.23 V.
- The Schmitt trigger output selects the charge or discharge phase, so
  `X` forms a triangle wave and `OSC` is a square wave with
  `f ~ I / (2 * C * dV)`, where `C` is the electrode plus pin and board
  capacitance and `dV ~ 0.78 V`.
- The bias current `I` comes from a high-resistance poly resistor and an NMOS
  diode. `RANGE` bypasses part of the resistor, giving `I ~ 1 uA`
  (`RANGE = 0`) or `I ~ 3.2 uA` (`RANGE = 1`).
- `EN = 0` stops the oscillator, cuts the bias, holds `OSC` high, and pulls the
  electrode to ground. The supply current is then below 1 nA.
- All unused digital outputs are tied low with `conb_1` cells.

Simulated after layout extraction (parasitic capacitance included), at
typical/27 °C/1.8 V. The electrode is modelled as `Cx` behind the 500 Ω pin
path, with 1 pF on the chip side:

| Cx    | f, RANGE = 0 | f, RANGE = 1 |
|-------|--------------|--------------|
| 4 pF  | 109 kHz      | 328 kHz      |
| 10 pF | 53 kHz       | 162 kHz      |
| 20 pF | 29 kHz       | 90 kHz       |
| 22 pF | 27 kHz       | 83 kHz       |
| 50 pF | 13 kHz       | 40 kHz       |

A 2 pF touch on a 20 pF electrode lowers the frequency by about 8 %. Across
process corners, -40 to 85 °C and 1.62 to 1.98 V, the oscillator runs at
8–17 kHz (50 pF, `RANGE = 0`) and 220–460 kHz (4 pF, `RANGE = 1`) without
missing or extra edges. It draws 2–15 µA. These are noiseless transient
simulations, so they say nothing about jitter from device noise. The absolute frequency varies
with process, so firmware should track a baseline rather than use fixed
thresholds.

## How to test

1. Connect a touch electrode to `ua[0]`. A copper pad of about 1 cm²
   works; cover it with tape or solder mask.
2. Set `ui_in[0]` (EN) = 1. Set `ui_in[1]` (RANGE) = 0 for large
   electrodes or long wires, and 1 for small ones.
3. Measure the frequency on `uo_out[0]`, e.g. by counting edges for 10 ms
   with the RP2040 on the demo board.
4. Track a slow-moving baseline of the frequency. Report a touch when the
   frequency drops below the baseline by a few percent; start at 3 % and tune.

With nothing connected, expect roughly 100–300 kHz. The chip pin, package
and board add a few pF.

## External hardware

- Touch electrode: a copper pad or any conductive surface, wired to `ua[0]`.
- A frequency counter, or the demo board's RP2040, on `uo_out[0]`.
