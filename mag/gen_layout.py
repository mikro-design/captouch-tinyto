#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
"""Scripted layout for tt_um_mikro_design_captouch (SKY130, magic).

Builds, in this directory:
  captouch_*.mag                     device cells (magic sky130 PCells, renamed)
  captouch_core.mag                  analog core: PMOS row / routing channel /
                                     NMOS + resistor + std-cell row
  tt_um_mikro_design_captouch.mag    TT 1x2 analog tile: pins, power stripes,
                                     core, tie-off row, pin routing

Netlist source of truth: ../xschem/captouch_core.sch (checked by `make lvs`).

Routing scheme (correct by construction, then verified by DRC/LVS):
  every device terminal gets a via1 and a vertical met2 stub into a single
  horizontal channel; every net owns one met3 track in that channel. Stub x
  positions are kept unique, so stubs never cross. met4 is only used at the
  top level for pin connections.

Usage: PDK_ROOT=... MAGIC=magic python3 gen_layout.py
"""
import os
import re
import subprocess
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
TOP = os.environ.get("TOP", "tt_um_mikro_design_captouch")
MAGIC = os.environ.get("MAGIC", "magic")
CORE = "captouch_core"
P = "captouch_"

# ----------------------------------------------------------------------------
# Netlist (must match xschem/captouch_core.sch)
# ----------------------------------------------------------------------------
# name, W, L, D, G, S   (bulk: PMOS -> VDPWR, NMOS -> VGND via the row rails)
PMOS = [
    ("MPEN", 2, 1, "RT", "EN_N", "VDPWR"),
    ("MPRG", 2, 1, "RM", "RANGE_N", "RT"),
    ("MP0", 4, 2, "PB", "PB", "VDPWR"),
    ("MPOFF", 0.5, 1, "PB", "EN", "VDPWR"),
    ("MP1", 4, 2, "PS", "PB", "VDPWR"),
    ("MPSW", 1, 1, "X", "CHG_N", "PS"),
    ("MS1", 0.84, 4, "SP", "X", "VDPWR"),
    ("MS2", 0.84, 1, "Y", "X", "SP"),
    ("MS3", 0.84, 2, "VGND", "Y", "SP"),
]
NMOS = [
    ("MN0", 2, 4, "NB", "NB", "VGND"),
    ("MNOFF", 0.5, 1, "NB", "EN_N", "VGND"),
    ("MN1", 2, 4, "PB", "NB", "VGND"),
    ("MN2", 2, 4, "NS", "NB", "VGND"),
    ("MNSW", 0.5, 1, "X", "CHG_N", "NS"),
    ("MNXOFF", 0.5, 1, "X", "EN_N", "VGND"),
    ("MS4", 0.42, 4, "SN", "X", "VGND"),
    ("MS5", 0.42, 1, "Y", "X", "SN"),
    ("MS6", 0.42, 2, "VDPWR", "Y", "SN"),
]
# name, segments, segment L (um), R1 net, R2 net   (xhigh_po, W = 0.35 um)
# Arrays are generated as parallel segments (snake 0; the snake option trips
# rpm.1 at its terminal end) and chained in series here with met1 straps,
# alternating bottom/top, so both ends land on top facing the channel.
RES = [("RB", 6, 20, "RT", "RM"), ("RA", 4, 10, "RM", "NB")]
# std cells, left to right, with pin access points (cell coords, um) on li1
STD_PINS = {
    "inv_1": {"A": (0.485, 1.195), "Y": (0.885, 1.9)},
    "nand2_1": {"B": (0.2625, 1.19), "Y": (0.70, 1.9), "A": (1.1075, 1.2)},
    "buf_2": {"A": (0.2625, 1.17), "X": (1.1875, 2.0)},
}
STD_W = {"tapvpwrvgnd_1": 0.46, "inv_1": 1.38, "nand2_1": 1.38, "buf_2": 1.84,
         "conb_1": 1.38, "fill_1": 0.46, "fill_2": 0.92}
STD = [
    ("xtapl", "tapvpwrvgnd_1", {}),
    ("x1", "inv_1", {"A": "EN", "Y": "EN_N"}),
    ("x2", "inv_1", {"A": "RANGE", "Y": "RANGE_N"}),
    ("x3", "nand2_1", {"A": "EN", "B": "Y", "Y": "CHG_N"}),
    ("x4", "buf_2", {"A": "CHG_N", "X": "OSC"}),
    ("xtapr", "tapvpwrvgnd_1", {}),
]
CORE_PORTS = ["VDPWR", "VGND", "X", "EN", "RANGE", "OSC"]

# ----------------------------------------------------------------------------
# Geometry helpers
# ----------------------------------------------------------------------------
GRID = 0.005


def s(v):
    """Snap to the 5 nm manufacturing grid."""
    return round(round(v / GRID) * GRID, 3)


def fmt(v):
    return f"{v:g}".replace(".", "p")


class Tcl:
    def __init__(self):
        self.metal = []     # painted first
        self.cuts = []      # contacts painted last (they replace metal)
        self.other = []

    def box(self, layer, x1, y1, x2, y2, cut=False):
        x1, x2 = sorted((s(x1), s(x2)))
        y1, y2 = sorted((s(y1), s(y2)))
        cmd = f"box {x1}um {y1}um {x2}um {y2}um; paint {layer}"
        (self.cuts if cut else self.metal).append(cmd)

    def centred(self, layer, x, y, w, h, cut=False):
        self.box(layer, x - w / 2, y - h / 2, x + w / 2, y + h / 2, cut)

    # contacts with the enclosures sky130 needs (magic contact sizes include
    # the base border; the extra metal covers the one-direction rules)
    def mcon(self, x, y):
        self.centred("metal1", x, y, 0.26, 0.32)
        self.centred("mcon", x, y, 0.17, 0.17, cut=True)

    def via1(self, x, y, horiz=False):
        w, h = (0.32, 0.26) if horiz else (0.26, 0.32)
        self.centred("metal1", x, y, w, h)
        self.centred("metal2", x, y, w, h)
        self.centred("via1", x, y, 0.26, 0.26, cut=True)

    def via2(self, x, y):
        self.centred("metal2", x, y, 0.28, 0.37)
        self.centred("metal3", x, y, 0.40, 0.40)
        self.centred("via2", x, y, 0.28, 0.28, cut=True)

    def via3(self, x, y):
        self.centred("metal3", x, y, 0.40, 0.44)
        self.centred("metal4", x, y, 0.40, 0.40)
        self.centred("via3", x, y, 0.32, 0.32, cut=True)

    def raw(self, cmd):
        self.other.append(cmd)

    def flush(self):
        out = self.other + self.metal + self.cuts
        self.metal, self.cuts, self.other = [], [], []
        return "\n".join(out)


def parse_mag(path):
    scale = 0.01
    rects, labels, layer = {}, {}, None
    for line in open(path):
        t = line.split()
        if not t:
            continue
        if t[0] == "magscale":
            scale = 0.01 * int(t[1]) / int(t[2])
        elif t[0] == "<<":
            layer = t[1]
        elif t[0] == "rect" and layer:
            rects.setdefault(layer, []).append(tuple(int(v) * scale for v in t[1:5]))
        elif t[0] == "rlabel":
            labels[t[-1]] = (int(t[2]) * scale, int(t[3]) * scale)
    return rects, labels


def touching(a, b):
    return a[0] <= b[2] and b[0] <= a[2] and a[1] <= b[3] and b[1] <= a[3]


def components(rs):
    rs = list(rs)
    parent = list(range(len(rs)))

    def find(i):
        while parent[i] != i:
            parent[i] = parent[parent[i]]
            i = parent[i]
        return i
    for i in range(len(rs)):
        for j in range(i + 1, len(rs)):
            if touching(rs[i], rs[j]):
                parent[find(i)] = find(j)
    groups = {}
    for i, r in enumerate(rs):
        groups.setdefault(find(i), []).append(r)
    out = []
    for g in groups.values():
        out.append((min(r[0] for r in g), min(r[1] for r in g),
                    max(r[2] for r in g), max(r[3] for r in g)))
    return out


class Cell:
    """Geometry of a generated device cell, in its own coordinates (um)."""

    def __init__(self, name):
        self.name = name
        rects, labels = parse_mag(os.path.join(HERE, name + ".mag"))
        m1 = components(rects.get("metal1", []) + rects.get("viali", []))
        self.terms = {}
        for lab, (x, y) in labels.items():
            for c in m1:
                if c[0] - 1e-6 <= x <= c[2] + 1e-6 and c[1] - 1e-6 <= y <= c[3] + 1e-6:
                    self.terms[lab] = c
        # guard-ring met1: the widest component (the one spanning the cell)
        self.guard = max(m1, key=lambda c: c[2] - c[0])
        allr = [r for k, v in rects.items() if k != "checkpaint" for r in v]
        self.bbox = (min(r[0] for r in allr), min(r[1] for r in allr),
                     max(r[2] for r in allr), max(r[3] for r in allr))


def rot180(c):
    return (-c[2], -c[3], -c[0], -c[1])


def shift(c, dx, dy):
    return (c[0] + dx, c[1] + dy, c[2] + dx, c[3] + dy)


# ----------------------------------------------------------------------------
# Magic runner
# ----------------------------------------------------------------------------
def run_magic(script, name):
    path = os.path.join(HERE, f".{name}.tcl")
    with open(path, "w") as f:
        f.write(script + "\nquit -noprompt\n")
    r = subprocess.run([MAGIC, "-dnull", "-noconsole", "-rcfile", ".magicrc", path],
                       cwd=HERE, capture_output=True, text=True)
    os.remove(path)
    errs = [l for l in r.stdout.splitlines() + r.stderr.splitlines()
            if re.search(r"error|can't|invalid command", l, re.I)]
    if r.returncode != 0 or errs:
        sys.stderr.write(r.stdout[-3000:] + r.stderr[-3000:])
        sys.exit(f"magic failed in {name}")


# ----------------------------------------------------------------------------
# Phase A: device cells
# ----------------------------------------------------------------------------
def devname(kind, w, l):
    return f"{P}{kind}fet_w{fmt(w)}_l{fmt(l)}"


def gen_devices():
    want = {}
    for _, w, l, *_ in PMOS:
        want[devname("p", w, l)] = ("sky130_fd_pr__pfet_01v8",
                                    f"w {w} l {l} m 1 nf 1 topc 0 botc 1 viagt 100 viagb 0")
    for _, w, l, *_ in NMOS:
        want[devname("n", w, l)] = ("sky130_fd_pr__nfet_01v8",
                                    f"w {w} l {l} m 1 nf 1 topc 1 botc 0 viagb 100 viagt 0")
    for _, nx, l, *_ in RES:
        want[f"{P}res_xhigh_0p35_l{fmt(l)}_x{nx}"] = ("sky130_fd_pr__res_xhigh_po_0p35",
                                                     f"l {l} nx {nx} snake 0 viagb 100 viagt 0")
    tcl = ["load __scratch -silent"]
    for i, (name, (dev, params)) in enumerate(want.items()):
        tcl += [f"box {i * 40}um 0 {i * 40}um 0",
                f"magic::gencell sky130::{dev} g{i} {params}",
                f"select cell g{i}",
                f"cellname rename [instance list celldef] {name}",
                f"load {name}", f"save {name}", "load __scratch -silent"]
    run_magic("\n".join(tcl), "devices")
    return {n: Cell(n) for n in want}


# ----------------------------------------------------------------------------
# Phase B/C: core cell
# ----------------------------------------------------------------------------
TRACK_PITCH = 0.8
STUB_W = 0.2
GAP = 1.0           # between device extents in a row
MIN_DX = 0.6        # min x distance between stubs of different devices


def build_core(cells):
    t = Tcl()
    stubs = []      # (x, y_from, net, kind) kind: 'v1' via1 already placed
    inst = []       # (cellname, instname, orient, x, y)

    # ---------------- bottom row (NMOS, resistors, std cells): rail at y=0
    xcur = 3.0
    row_top = 0.0
    # resistor arrays: unrotated (R1_i on top), chained in series
    for name, nx, l, n1, n2 in RES:
        c = cells[f"{P}res_xhigh_0p35_l{fmt(l)}_x{nx}"]
        g = c.guard
        oy = -(g[1] + g[3]) / 2
        ox = xcur - c.bbox[0]
        inst.append((c.name, name, None, ox, oy))
        for i in range(nx - 1):
            end = "R2" if i % 2 == 0 else "R1"
            a = shift(c.terms[f"{end}_{i}"], ox, oy)
            b = shift(c.terms[f"{end}_{i + 1}"], ox, oy)
            ym = (a[1] + a[3]) / 2
            t.box("metal1", a[0], ym - 0.2, b[2], ym + 0.2)
        for lab, net in (("R1_0", n1), (f"R1_{nx - 1}", n2)):
            tm = shift(c.terms[lab], ox, oy)
            xc = (tm[0] + tm[2]) / 2
            t.via1(xc, tm[3] - 0.16)
            stubs.append((xc, tm[3] - 0.16, net, name))
        row_top = max(row_top, c.bbox[3] + oy)
        xcur = ox + c.bbox[2] + GAP + 0.5

    for name, w, l, d, g_, s_ in NMOS:
        c = cells[devname("n", w, l)]
        gd = c.guard
        oy = -(gd[1] + gd[3]) / 2
        ox = xcur - c.bbox[0]
        inst.append((c.name, name, None, ox, oy))
        for lab, net in (("D", d), ("S", s_)):
            tm = shift(c.terms[lab], ox, oy)
            xc = (tm[0] + tm[2]) / 2
            t.via1(xc, tm[3] - 0.16)
            stubs.append((xc, tm[3] - 0.16, net, name))
        tm = shift(c.terms["G"], ox, oy)
        xc, yc = (tm[0] + tm[2]) / 2, (tm[1] + tm[3]) / 2
        t.via1(xc, yc, horiz=True)
        stubs.append((xc, yc, g_, name))
        row_top = max(row_top, c.bbox[3] + oy)
        xcur = ox + c.bbox[2] + GAP

    # std cells, abutted, VGND rail on y=0
    xcur += 1.0
    std_x0 = xcur
    for name, cell, pins in STD:
        inst.append((f"sky130_fd_sc_hd__{cell}", name, None, xcur, 0.0))
        for pin, net in pins.items():
            px, py = STD_PINS[cell][pin]
            x, y = xcur + px, py
            t.mcon(x, y)
            t.via1(x, y)
            stubs.append((x, y, net, "std"))
        xcur += STD_W[cell]
    # std-cell VPWR rail -> VDPWR (above the left tap cell)
    t.via1(std_x0 + 0.23, 2.72)
    stubs.append((std_x0 + 0.23, 2.72, "VDPWR", "std"))
    row_top = max(row_top, 2.96)
    btm_right = xcur

    # ---------------- top row (PMOS), rail at y_prail, placed after channel
    nets = sorted({n for st in stubs for n in [st[2]]} |
                  {n for d in PMOS for n in d[3:]} | {"VDPWR", "VGND"})
    # keep ports and power at the outside of the channel for readability
    order = ["VGND", "X", "EN", "RANGE", "OSC"] + \
        [n for n in nets if n not in CORE_PORTS] + ["VDPWR"]
    chan_lo = row_top + 1.5
    track_y = {n: chan_lo + 0.5 + i * TRACK_PITCH for i, n in enumerate(order)}
    chan_hi = chan_lo + 0.5 + (len(order) - 1) * TRACK_PITCH + 0.5

    pmos_depth = max(((cells[devname("p", w, l)].guard[1] + cells[devname("p", w, l)].guard[3]) / 2
                      - cells[devname("p", w, l)].bbox[1]) for _, w, l, *_ in PMOS)
    y_prail = chan_hi + 1.5 + pmos_depth

    # place PMOS so their stub x's avoid all bottom-row stubs
    bx = sorted(st[0] for st in stubs)

    def clear(xs):
        return all(abs(x - b) >= MIN_DX for x in xs for b in bx)

    xcur = 3.0
    top_stubs = []
    for name, w, l, d, g_, s_ in PMOS:
        c = cells[devname("p", w, l)]
        gd = c.guard
        oy = y_prail - (gd[1] + gd[3]) / 2
        ox = xcur - c.bbox[0]
        rel = [((c.terms[k][0] + c.terms[k][2]) / 2) for k in ("D", "S", "G")]
        while not clear([ox + r for r in rel]):
            ox += 0.05
        inst.append((c.name, name, None, ox, oy))
        for lab, net in (("D", d), ("S", s_)):
            tm = shift(c.terms[lab], ox, oy)
            xc = (tm[0] + tm[2]) / 2
            t.via1(xc, tm[1] + 0.16)
            top_stubs.append((xc, tm[1] + 0.16, net, name))
        tm = shift(c.terms["G"], ox, oy)
        xc, yc = (tm[0] + tm[2]) / 2, (tm[1] + tm[3]) / 2
        t.via1(xc, yc, horiz=True)
        top_stubs.append((xc, yc, g_, name))
        xcur = ox + c.bbox[2] + GAP
    top_right = xcur
    # merged n-well over the whole PMOS row (all wells are at VDPWR)
    nw = [shift(cells[i[0]].bbox, i[3], i[4]) for i in inst if i[1] in {p[0] for p in PMOS}]
    t.box("nwell", min(b[0] for b in nw), min(b[1] for b in nw),
          max(b[2] for b in nw), max(b[3] for b in nw))
    stubs += top_stubs

    # ---------------- rails and rail-to-track straps
    gh = cells[devname("n", 2, 4)].guard
    hh = (gh[3] - gh[1]) / 2
    t.box("metal1", 0.3, -hh, btm_right, hh)                 # VGND (NMOS bulk)
    gp = cells[devname("p", 4, 2)].guard
    hp = (gp[3] - gp[1]) / 2
    t.box("metal1", 0.3, y_prail - hp, top_right, y_prail + hp)   # VDPWR
    t.via1(0.7, 0.0)
    stubs.append((0.7, 0.0, "VGND", "rail"))
    t.via1(1.5, y_prail)
    stubs.append((1.5, y_prail, "VDPWR", "rail"))

    # ---------------- sanity: stub x separation
    xs = sorted(stubs)
    for a, b in zip(xs, xs[1:]):
        lim = MIN_DX if a[3] != b[3] else 0.4
        if b[0] - a[0] < lim - 1e-6:
            sys.exit(f"stub conflict: {a} vs {b}")

    # ---------------- stubs, vias and tracks
    span = {}
    for x, y, net, _ in stubs:
        ty = track_y[net]
        t.box("metal2", x - STUB_W / 2, min(y, ty), x + STUB_W / 2, max(y, ty))
        t.via2(x, ty)
        lo, hi = span.get(net, (x, x))
        span[net] = (min(lo, x), max(hi, x))
    for net, (lo, hi) in span.items():
        ty = track_y[net]
        t.box("metal3", lo - 0.3, ty - 0.2, hi + 0.3, ty + 0.2)

    # ---------------- port labels on the tracks
    for net in CORE_PORTS:
        lo, hi = span[net]
        ty = track_y[net]
        t.raw(f"box {s(lo - 0.25)}um {s(ty - 0.15)}um {s(lo + 0.25)}um {s(ty + 0.15)}um")
        t.raw(f"label {net} FreeSans 0.2u -metal3")
        t.raw("port make")
        t.raw(f"port use {'ground' if net == 'VGND' else 'power' if net == 'VDPWR' else 'signal'}")
        t.raw(f"port class {'output' if net == 'OSC' else 'input' if net in ('EN', 'RANGE') else 'bidirectional'}")

    tcl = [f"load {CORE} -silent", "snap internal"]
    for cell, name, orient, x, y in inst:
        o = f" {orient}" if orient else ""
        tcl.append(f"getcell {cell}{o} child 0 0 parent {s(x)}um {s(y)}um")
        tcl.append(f"identify {name}")
    tcl.append(t.flush())
    tcl += ["select clear", f"save {CORE}"]
    run_magic("\n".join(tcl), "core")
    return {"track_y": track_y, "span": span}


# ----------------------------------------------------------------------------
# Top cell
# ----------------------------------------------------------------------------
TILE_DEF = "tt_analog_1x2.def"
CORE_ORIGIN = (20.0, 80.0)
TIE_Y = 205.0       # tie-off row (VGND rail centre)
STRIPES = {"VDPWR": 1.0, "VGND": 4.0}
STRIPE_W = 2.0


def def_pins():
    pins = {}
    txt = open(os.path.join(HERE, TILE_DEF)).read()
    for m in re.finditer(r"- (\S+) \+ NET .*?LAYER \S+ \( (-?\d+) (-?\d+) \) \( (-?\d+) (-?\d+) \)"
                         r"\s+\+ PLACED \( (\d+) (\d+) \)", txt, re.S):
        n, x1, y1, x2, y2, px, py = m.groups()
        pins[n] = ((int(px) + int(x1)) / 1000, (int(py) + int(y1)) / 1000,
                   (int(px) + int(x2)) / 1000, (int(py) + int(y2)) / 1000)
    return pins


def build_top(core):
    pins = def_pins()
    t = Tcl()
    tcl = [f"def read {TILE_DEF}", f"cellname rename tt_um_template {TOP}",
           f"load {TOP}", "snap internal"]
    # power stripes (met4, full height, ports)
    for net, x in STRIPES.items():
        tcl += [f"box {x}um 5um {x + STRIPE_W}um 220.76um", "paint met4",
                f"label {net} FreeSans 0.25u -met4", "port make",
                f"port use {'ground' if net == 'VGND' else 'power'}",
                "port class bidirectional", "port connections n s e w"]
    sx = {n: x + STRIPE_W / 2 for n, x in STRIPES.items()}

    # ---------------- core
    cx, cy = CORE_ORIGIN
    tcl.append(f"getcell {CORE} child 0 0 parent {cx}um {cy}um")
    tcl.append("identify core")
    ty = {n: y + cy for n, y in core["track_y"].items()}
    span = {n: (a + cx, b + cx) for n, (a, b) in core["span"].items()}

    def pin_x(n):
        p = pins[n]
        return (p[0] + p[2]) / 2

    # power: extend tracks left onto the stripes
    for net in ("VDPWR", "VGND"):
        t.box("metal3", sx[net] - 0.3, ty[net] - 0.2, span[net][0] + 0.3, ty[net] + 0.2)
        t.via3(sx[net], ty[net])
    # signals up to the top pins
    for net, pin in (("EN", "ui_in[0]"), ("RANGE", "ui_in[1]"), ("OSC", "uo_out[0]")):
        x = pin_x(pin)
        t.box("metal3", span[net][0], ty[net] - 0.2, x + 0.3, ty[net] + 0.2)
        t.via3(x, ty[net])
        t.box("metal4", x - 0.15, ty[net], x + 0.15, pins[pin][3])
    # electrode down to ua[0]
    x = pin_x("ua[0]")
    t.box("metal3", span["X"][0], ty["X"] - 0.2, x + 0.3, ty["X"] + 0.2)
    t.via3(x, ty["X"])
    t.box("metal4", pins["ua[0]"][0], pins["ua[0]"][1], pins["ua[0]"][2], ty["X"])

    # ---------------- tie-off row: one conb_1 under each unused output pin
    tied = [f"uio_oe[{i}]" for i in range(7, -1, -1)] + \
           [f"uio_out[{i}]" for i in range(7, -1, -1)] + [f"uo_out[{i}]" for i in range(7, 0, -1)]
    tied.sort(key=pin_x)
    x0 = pin_x(tied[0]) - 1.035 - 0.46
    tcl.append(f"getcell sky130_fd_sc_hd__tapvpwrvgnd_1 child 0 0 parent {s(x0)}um {TIE_Y}um")
    tcl.append("identify ttap0")
    for k, pin in enumerate(tied):
        px = pin_x(pin)
        xc = px - 1.035
        for cell, off, nm in (("conb_1", 0.0, f"xtie{k}"), ("tapvpwrvgnd_1", 1.38, f"ttap{k + 1}"),
                              ("fill_2", 1.84, f"tfill{k}")):
            if cell == "fill_2" and k == len(tied) - 1:
                continue
            tcl.append(f"getcell sky130_fd_sc_hd__{cell} child 0 0 parent {s(xc + off)}um {TIE_Y}um")
            tcl.append(f"identify {nm}")
        # LO pin: staggered stack li1 -> met4, then up to the pin
        y = TIE_Y
        t.box("metal1", px - 0.13, y + 1.05, px + 0.13, y + 2.05)
        t.centred("mcon", px, y + 1.2, 0.17, 0.17, cut=True)
        t.via1(px, y + 1.85)
        t.box("metal2", px - 0.13, y + 1.85, px + 0.13, y + 2.6)
        t.via2(px, y + 2.6)
        t.box("metal3", px - 0.2, y + 2.6, px + 0.2, y + 3.3)
        t.via3(px, y + 3.3)
        t.box("metal4", px - 0.15, y + 3.3, px + 0.15, pins[pin][3])
    x1 = pin_x(tied[-1]) - 1.035 + 1.84
    # rails to the stripes
    t.box("metal1", sx["VGND"] - 0.4, TIE_Y - 0.24, x1, TIE_Y + 0.24)
    t.box("metal1", sx["VDPWR"] - 0.4, TIE_Y + 2.48, x1, TIE_Y + 2.96)
    for net, y in (("VGND", TIE_Y), ("VDPWR", TIE_Y + 2.72)):
        x = sx[net]
        t.via1(x, y)
        t.centred("metal2", x, y, 0.6, 0.6)
        t.via2(x, y)
        t.centred("metal3", x, y, 0.6, 0.6)
        t.via3(x, y)

    tcl.append(t.flush())
    tcl += ["select clear", f"save {TOP}"]
    run_magic("\n".join(tcl), "top")


def main():
    for f in os.listdir(HERE):
        if (f.startswith(P) and f.endswith(".mag")) or f == f"{TOP}.mag":
            os.remove(os.path.join(HERE, f))
    cells = gen_devices()
    core = build_core(cells)
    build_top(core)
    print(f"layout written: {CORE}.mag, {TOP}.mag")


if __name__ == "__main__":
    main()
