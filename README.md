![](../../workflows/gds/badge.svg) ![](../../workflows/docs/badge.svg)

# Capacitive Touch Sensor — Tiny Tapeout analog project (SKY130)

A self-capacitance touch sensor front-end built around a first-order
switched-capacitor sigma-delta (charge-balance) modulator. The electrode on
`ua[0]` is charged and dumped into a virtual-ground integrator every clock
cycle. A programmable capacitor DAC subtracts the untouched electrode's
charge, so a touch of a fraction of a pF swings the output bitstream on
`uo_out[0]` across a large part of its range. `GAIN` and `RANGE` set the
full scale from 1.3 pF up to about 45 pF. It draws about 10 µA at a
250 kHz clock (about 12.3 µA at RANGE 2 and 3, where the OTA gets extra
current for the large electrodes). Built as a custom-GDS analog
project for a Tiny Tapeout SKY130 shuttle, starting from
[TinyTapeout/ttsky-analog-template](https://github.com/TinyTapeout/ttsky-analog-template).

- Datasheet (operation, simulated performance, how to test): [docs/info.md](docs/info.md)
- Analog specs: https://tinytapeout.com/specs/analog/

| Pin | Function |
|-----|----------|
| `ua[0]` | Touch electrode |
| `clk` | Modulator clock, one sample per cycle (250 kHz; 62.5 to 250 kHz simulated) |
| `ui_in[0]` | EN: 1 = run, 0 = stop, electrode grounded |
| `ui_in[5:1]` | COMP[4:0]: baseline compensation, 0.2 pF per LSB; each LSB cancels about 1.2 pF × M of electrode (after layout) |
| `ui_in[7:6]` | GAIN[1:0]: full scale ≈ (GAIN + 1) × 1.2 pF × M of electrode capacitance |
| `uio_in[1:0]` | RANGE[1:0]: VCM = VDPWR / 6, 12, 24 or 48, so M = 1, 2.2, 4.6 or 9.4 (full scale 2.5, 5.4, 11, 23 pF at GAIN = 1; up to 45 pF at GAIN = 3). RANGE[1] = 1 also switches out part of the OTA's Miller capacitor and adds about 2.8 µA of OTA current (first stage and output pull-up) for the large electrodes of RANGE 2/3 |
| `uo_out[0]` | BIT: 1-bit output; its density of ones rises linearly with the electrode capacitance above the `COMP` baseline |

Tile: 1x2 (161 × 225.76 µm), 1.8 V `VDPWR` only, 1 analog pin.

## Repository layout

| Path | Contents |
|------|----------|
| `xschem/captouch_sdm.sch` | **Source of truth.** Modulator schematic: bias, VCM divider, OTA, comparator, switches, capacitor DACs, clock logic |
| `xschem/tt_um_mikro_design_captouch.sch` | Top level with all TT pins, the modulator, and tie cells for unused outputs |
| `mag/gen_layout.py` | Layout generator. Builds the device cells, the modulator block and the full tile in magic |
| `mag/*.mag` | Generated layout. Commit it, but edit the generator rather than the `.mag` files |
| `sim/sweep.py` | ngspice sweeps: transfer function, RANGE settings, PVT corners, clock rate, enable/disable, Monte Carlo mismatch, readout |
| `sim/noise.py` | Transient noise: device noise from an ngspice `.noise` analysis plus kT/C, injected into the transient; resolution of one reading |
| `sim/dynamic.py` | Sine test: the electrode capacitance swings as a sine; SINAD, ENOB, THD and SFDR of counter and sinc² readings, optionally at a process corner |
| `mag/extract.tcl`, `mag/pex_fix.py` | Extraction for LVS, and for simulation with wire resistance and capacitance |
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
make sim        # pre-layout: transfer, RANGE settings, 45 PVT conditions at RANGE 0
                #   and 3, clock rate, enable
make mc         # pre-layout Monte Carlo mismatch, 30 samples at RANGE 0 and 3
make noise      # pre-layout transient noise: resolution of one reading (hours)
make dynamic    # pre-layout sine test: ENOB, SINAD, THD, SFDR (hours)
make read       # readout: counts for 15/16/17 and 35/36/37 pF electrodes
make layout     # regenerate mag/*.mag from mag/gen_layout.py
make drc        # magic DRC, full rules
make lvs        # extracted layout vs. xschem netlist (netgen), device sizes checked
make pex        # the sweeps, 15-sample Monte Carlo and the sine test on the
                #   extracted tile (wire resistance and capacitance)
make gds        # write gds/ and lef/, then commit them
make all        # layout + drc + lvs + gds
```

The sweeps run up to `JOBS` (default 12) single-threaded ngspice processes.

Every push runs the Tiny Tapeout GDS action and precheck in CI. The precheck
covers magic and KLayout DRC plus the pin, boundary, power-pin and
analog-pin checks.

### Changing the design

The device lists in `mag/gen_layout.py` (`PMOS`, `NMOS`, `RES`, `CAP`, `STD`)
mirror `xschem/captouch_sdm.sch`. Change both, then run `make layout drc lvs`.
LVS fails if they disagree, including on device sizes.

Layout scheme:

- **Block**: the whole modulator is one cell, about 120 × 124 µm, in the top
  right corner of the tile under the pins. On its floor sit the bias and
  `VCM`-divider resistor arrays, with CMB and CM above the bias resistor and
  CINT beside them, over silicon of their own (their bottom plates are on
  `OUT`, the integrator output). Above them: the NMOS row, the main routing
  channel, the PMOS row, a standard-cell row, the digital routing channel and
  a second standard-cell row.
- **Routing**: every device terminal, resistor tap and pin gets a vertical
  met2 stub to a met1 track of its net in one of the two channels. A net used
  on both sides of the PMOS row has a track in each, joined by a met2
  feedthrough. Two stubs may share an x position only if their vertical spans
  do not overlap, and nets whose spans along a channel do not overlap share a
  track. The comparator nets stay 3 µm (stubs) and four tracks (tracks) from
  the switched-capacitor nodes. The generator refuses to write a layout in
  which two stubs could touch. The electrode is the exception: from its track
  it runs down the block's right edge on a 1 µm met4 strap (two cuts per
  via), because resistance in series with the electrode slows the settling
  at the top of the widest range (a 0.2 µm met2 stub there was about 34 Ω).
- **Capacitors** (MIM, met3/met4): the other plates hang in columns from the
  top of the block over the rows and channels. The rows use only li and met1
  and the channels met1 and met2, so the grounded bottom plates (met3) shield
  what is under them. Each top plate reaches its stub through a via stack in
  the gap next to it; the grounded bottom plates run down the right edge of
  their column on met4 to the NMOS row's ground rail.
- **Top level**: met4 pin lines down to via stacks on the block's top edge;
  the electrode leaves below the block's right end, straight down to `ua[0]`
  on a 1 µm met4 line (about 52 Ω from `ua[0]` to the switches, extracted);
  2 µm power straps (VGND on met4, VDPWR on met3) to the stripes on the left.
- `make pex` extracts a flat copy of the tile: magic's hierarchical resistance
  extraction cannot handle MIM cells over cells with wells. The flat copy also
  gets the wire resistance inside the block, which the hierarchical extraction
  used for the first layout left out (see `docs/info.md`).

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
