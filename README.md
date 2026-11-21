![](../../workflows/gds/badge.svg) ![](../../workflows/docs/badge.svg)

# Capacitive Touch Sensor — Tiny Tapeout analog project (SKY130)

A self-capacitance touch sensor front-end: a relaxation oscillator whose
timing capacitor is the touch electrode on `ua[0]`. Its output frequency on
`uo_out[0]` drops when a finger adds capacitance. Built as a custom-GDS
analog project for a Tiny Tapeout SKY130 shuttle, starting from
[TinyTapeout/ttsky-analog-template](https://github.com/TinyTapeout/ttsky-analog-template).

- Datasheet (operation, simulated performance, how to test): [docs/info.md](docs/info.md)
- Analog specs: https://tinytapeout.com/specs/analog/

| Pin | Function |
|-----|----------|
| `ua[0]` | Touch electrode |
| `ui_in[0]` | EN: 1 = run, 0 = stop and ground the electrode |
| `ui_in[1]` | RANGE: charge current ~1 µA (0) or ~3.2 µA (1) |
| `uo_out[0]` | OSC: square wave, f ~ 1 / electrode capacitance |

Tile: 1x2 (161 × 225.76 µm), 1.8 V `VDPWR` only, 1 analog pin.

## Repository layout

| Path | Contents |
|------|----------|
| `xschem/captouch_core.sch` | **Source of truth.** Analog core schematic: bias, mirrors, switches, Schmitt trigger, logic |
| `xschem/tt_um_mikro_design_captouch.sch` | Top level with all TT pins, the core, and tie cells for unused outputs |
| `mag/gen_layout.py` | Layout generator. Builds device cells, the core and the full tile in magic |
| `mag/*.mag` | Generated layout. Commit it, but edit the generator rather than the `.mag` files |
| `sim/sweep.py` | ngspice sweeps: electrode capacitance, PVT corners, enable/disable |
| `gds/`, `lef/` | Exported layout and abstract. **Commit these**; CI builds from them |
| `src/project.v` | Blackbox Verilog stub declaring the macro's ports |
| `docs/` | Datasheet source for the Tiny Tapeout website |

## Setup

Tools: [magic](http://opencircuitdesign.com/magic/), [netgen](http://opencircuitdesign.com/netgen/),
[xschem](https://xschem.sourceforge.io/), [ngspice](https://ngspice.sourceforge.io/),
[ciel](https://github.com/fossi-foundation/ciel) (`pip install ciel`), and Python 3.

```sh
make pdk        # SKY130 PDK at the version the TT precheck uses, into ~/.ciel
```

Override tool paths or the PDK location with `make MAGIC=... NETGEN=... PDK_ROOT=...`.

## Flow

```sh
make sim        # pre-layout: C sweep, 90 PVT corners, enable test
make layout     # regenerate mag/*.mag from mag/gen_layout.py
make drc        # magic DRC, full rules
make lvs        # extracted layout vs. xschem netlist (netgen), W/L checked
make pex        # post-layout sweeps on the extracted tile with parasitics
make gds        # write gds/ and lef/, then commit them
make all        # layout + drc + lvs + gds
```

Every push runs the Tiny Tapeout GDS action and precheck in CI. The precheck
covers magic and KLayout DRC plus the pin, boundary, power-pin and
analog-pin checks.

### Changing the design

The device list in `mag/gen_layout.py` (`PMOS`, `NMOS`, `RES`, `STD`) mirrors
`xschem/captouch_core.sch`. Change both, then run `make layout drc lvs`.
LVS fails if they disagree.

The generator uses one routing scheme throughout. Each device terminal gets
a via1 and a met2 stub into a single horizontal channel, and each net owns
one met3 track there. Stubs keep distinct x positions, so they never cross.
At the top level, met4 connects the core to the pins and power stripes.

## Rules the precheck enforces

- **Analog pins:** `analog_pins: N` in `info.yaml` means `ua[0]`…`ua[N-1]`
  must each touch metal **and** have a description in `pinout`, and no other
  `ua` pin may touch metal. Analog pins are billed per pin.
- **Digital outputs:** no floating outputs. Unused `uo_out`, `uio_out` and
  `uio_oe` are tied low here with one `sky130_fd_sc_hd__conb_1` per pin,
  which also keeps LVS free of shorted ports.
- **Power:** the LEF and `src/project.v` must declare the same power pins.
  Power ports must be met4, at least 1.2 µm wide, and reach within 10 µm of
  both the bottom and top edges.
- **Layers:** met5 is forbidden. n-well must be at least 0.7 µm from the
  high-resistance poly implant (urpm).

## Enable GitHub Pages

The `viewer` job needs Pages to be enabled with source **GitHub Actions**:
https://tinytapeout.com/faq/#my-github-action-is-failing-on-the-pages-part

## Resources

- [Tiny Tapeout analog specs](https://tinytapeout.com/specs/analog/)
- [FAQ](https://tinytapeout.com/faq/)
- [Submit to the next shuttle](https://app.tinytapeout.com/)
- [Community Discord](https://tinytapeout.com/discord)
