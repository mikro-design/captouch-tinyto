![](../../workflows/gds/badge.svg) ![](../../workflows/docs/badge.svg)

# Capacitive Touch Sensor — Tiny Tapeout analog project (SKY130)

An analog capacitive touch sensing front-end, built as a custom-GDS analog
project for a Tiny Tapeout SKY130 shuttle. Based on
[TinyTapeout/ttsky-analog-template](https://github.com/TinyTapeout/ttsky-analog-template).

- Datasheet: [docs/info.md](docs/info.md)
- Analog specs: https://tinytapeout.com/specs/analog/

## Repository layout

| Path | Contents |
|------|----------|
| `info.yaml` | Project metadata, tile size, analog pin count, pinout |
| `src/project.v` | Blackbox Verilog stub declaring the macro's ports (no logic) |
| `xschem/` | Schematics and symbols (`xschemrc` loads the SKY130 PDK) |
| `sim/` | ngspice testbenches; xschem writes netlists here |
| `mag/` | Magic layout, tile templates (DEF) and batch scripts |
| `gds/`, `lef/` | Exported layout and abstract. **Commit these**; CI builds from them |
| `docs/` | Datasheet source for the Tiny Tapeout website |

Top cell: `tt_um_mikro_design_captouch`, 1x2 tile (161 × 225.76 µm), 1.8 V
`VDPWR` only.

## Setup

Tools: [magic](http://opencircuitdesign.com/magic/), [xschem](https://xschem.sourceforge.io/),
[ngspice](https://ngspice.sourceforge.io/), [KLayout](https://www.klayout.de/),
and [ciel](https://github.com/fossi-foundation/ciel) (`pip install ciel`).

```sh
make pdk        # SKY130 PDK at the version the TT precheck uses, into ~/.ciel
```

To use a PDK installed elsewhere, pass `PDK_ROOT=...` to `make` or set it in
your environment. `mag/.magicrc` and `xschem/xschemrc` both read it.

## Flow

1. **Schematic + simulation:** `make xschem`. Put schematics in `xschem/`
   and testbenches alongside. Netlists and ngspice runs go to `sim/`.
2. **Layout:** `make magic` opens `mag/tt_um_mikro_design_captouch.mag`.
   The tile already has every pin placed, `VDPWR`/`VGND` stripes on met4, and
   a short met4 stub on `ua[0]` for the touch electrode.
3. **Check:** `make drc` runs a full magic DRC.
4. **Export:** `make gds` writes `gds/` and `lef/`. Commit them.
5. **CI:** every push runs the GDS action and the full Tiny Tapeout precheck
   (magic + KLayout DRC, pin, boundary, power-pin and analog-pin checks), then
   publishes a 3D viewer to GitHub Pages.

`make init` recreates the empty tile from the DEF template. It refuses to
overwrite an existing `.mag`, so delete that file first if you really want
to start over.

## Rules the precheck enforces

- **Analog pins:** `analog_pins: N` in `info.yaml` means `ua[0]`…`ua[N-1]`
  must each touch metal **and** have a description in the `pinout` section,
  and no other `ua` pin may touch metal. Each analog pin also adds to the
  project cost. An analog project needs at least one (here, `ua[0]`).
- **Power:** the LEF and `src/project.v` must declare the same power pins.
  Power ports must be met4, at least 1.2 µm wide, and reach within 10 µm of
  both the bottom and top edges of the tile. The starter stripes run
  y = 5 … 220.76 µm.
- **Boundary:** nothing may extend outside the tile, and the top cell name
  must match `top_module`.

### Switching to the 3.3 V supply (VAPWR)

The 3.3 V tile is narrower (145.36 µm) and has different pin positions, so
switch before drawing any real layout:

1. `uses_vapwr: true` in `info.yaml`
2. Uncomment `VAPWR` in `src/project.v`
3. `rm mag/tt_um_mikro_design_captouch.mag && make init VAPWR=1 && make gds`

## Enable GitHub Pages

The `viewer` job needs Pages to be enabled with source **GitHub Actions**:
https://tinytapeout.com/faq/#my-github-action-is-failing-on-the-pages-part

## Resources

- [Tiny Tapeout analog specs](https://tinytapeout.com/specs/analog/)
- [FAQ](https://tinytapeout.com/faq/)
- [Submit to the next shuttle](https://app.tinytapeout.com/)
- [Community Discord](https://tinytapeout.com/discord)
