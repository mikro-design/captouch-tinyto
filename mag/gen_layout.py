#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
"""Scripted layout for tt_um_mikro_design_captouch (SKY130, magic).

Builds, in this directory:
  captouch_*.mag                     device cells (magic sky130 PCells, renamed)
  captouch_sdm_core.mag              modulator core: PMOS + std-cell row / routing
                                     channel / resistor + NMOS row
  captouch_sdm_caps.mag              MIM capacitor bank
  tt_um_mikro_design_captouch.mag    TT 1x2 analog tile: pins, power stripes,
                                     core, capacitor bank, tie-off row, routing

Netlist source of truth: ../xschem/captouch_sdm.sch (checked by `make lvs`).

Routing scheme (correct by construction, then verified by DRC/LVS):
  core: every device terminal gets a via1 and a vertical met2 stub into one
  horizontal channel; every net owns one met3 track there. Two stubs may
  share an x position only if their vertical spans do not overlap (nets of
  the bottom row take the low tracks, PMOS-only nets the high ones); the
  generator checks this and refuses to write a layout that violates it.
  everything else: met4. Nets that leave the core drop from their track
  through a via3 on a met4 line to the core edge: capacitor and electrode
  nets (lowest tracks) downwards, pin nets (highest tracks) upwards, so the
  two kinds of drop never overlap.
  capacitor bank: columns of MIM plates, right-aligned. Bottom-plate
  contacts (met4 strips on the right) of grounded plates are merged and run
  down to a met4 ground bus; top plates leave on met4 through a corridor on
  the left of each column and run up to the core.

Usage: PDK_ROOT=... MAGIC=magic python3 gen_layout.py
"""
import os
import re
import subprocess
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
TOP = os.environ.get("TOP", "tt_um_mikro_design_captouch")
MAGIC = os.environ.get("MAGIC", "magic")
PDK_ROOT = os.environ.get("PDK_ROOT", os.path.expanduser("~/.ciel"))
PDK = os.environ.get("PDK", "sky130A")
CORE = "captouch_sdm_core"
CAPS = "captouch_sdm_caps"
P = "captouch_"

# ----------------------------------------------------------------------------
# Netlist (must match xschem/captouch_sdm.sch)
# ----------------------------------------------------------------------------
# name, W, L, D, G, S   (bulk: PMOS -> VDPWR, NMOS -> VGND via the row rails)
PMOS = [
    ("MPEN", 2, 0.5, "RT", "EN_N", "VDPWR"),
    ("MPB0", 4, 1, "PB", "PB", "VDPWR"),
    ("MPOFF", 0.42, 1, "PB", "EN", "VDPWR"),
    ("MPDV", 2, 0.5, "DT", "EN_N", "VDPWR"),
    ("MP5", 8, 1, "TAIL", "PB", "VDPWR"),
    ("MP1", 8, 2, "N1", "GP1", "TAIL"),
    ("MP2", 8, 2, "N2", "GP2", "TAIL"),
    ("MP7", 8, 1, "OUT", "PB", "VDPWR"),
    ("MCP", 0.42, 2, "CMPN", "OUT", "VDPWR"),
] + [(f"MPC{i}", 0.84, 0.15, f"CT{i}", "P1B", "VDPWR") for i in range(5)] + \
    [(f"MPF{i}", 0.84, 0.15, f"FT{i}", "P1B", "VDPWR") for i in range(3)]
NMOS = [
    ("MNB0", 2, 2, "NB", "NB", "VGND"),
    ("MNOFF", 0.42, 1, "NB", "EN_N", "VGND"),
    ("MNB1", 2, 2, "PB", "NB", "VGND"),
    ("MN3", 4, 2, "N1", "NG", "VGND"),
    ("MN4", 4, 2, "N2", "NG", "VGND"),
    ("MN6", 8, 2, "OUT", "N2X", "VGND"),
    ("MNZ", 1, 1, "NZ", "VDPWR", "N2X"),
    ("MCN", 0.42, 2, "CMPN", "OUT", "VGND"),
    ("MNOUT", 0.42, 1, "OUT", "EN_N", "VGND"),
    ("MNSOFF", 0.42, 1, "S", "EN_N", "VGND"),
    ("MXD", 4, 0.15, "X", "P1", "VGND"),
    ("MXT", 4, 0.15, "X", "P2", "S"),
    ("MR0", 1, 0.5, "V6", "SL0", "VCM"),
    ("MR1", 1, 0.5, "V12", "SL1", "VCM"),
    ("MR2", 1, 0.5, "V24", "SL2", "VCM"),
    ("MR3", 1, 0.5, "V48", "SL3", "VCM"),
] + [(f"MNC{i}", 0.84, 0.15, f"CT{i}", f"TC{i}", "S") for i in range(5)] + \
    [(f"MNF{i}", 0.84, 0.15, f"FT{i}", f"TF{i}", "S") for i in range(3)] + [
    # OTA chopper (CH from xch/xchb): input pair gates, mirror diode, 2nd-stage input
    ("MCHA1", 0.84, 0.15, "S", "CHB", "GP1"),
    ("MCHB1", 0.84, 0.15, "VCM", "CH", "GP1"),
    ("MCHA2", 0.84, 0.15, "VCM", "CHB", "GP2"),
    ("MCHB2", 0.84, 0.15, "S", "CH", "GP2"),
    ("MCHAM", 0.84, 0.15, "N1", "CHB", "NG"),
    ("MCHBM", 0.84, 0.15, "N2", "CH", "NG"),
    ("MCHAO", 0.84, 0.15, "N2", "CHB", "N2X"),
    ("MCHBO", 0.84, 0.15, "N1", "CH", "N2X"),
]
# xhigh_po (W = 0.35 um) chains: name, segment L, nodes (segments + 1).
# Arrays are generated as parallel segments (snake 0; the snake option trips
# rpm.1) and chained in series here with met1 straps, alternating bottom/top.
# Both ends (segment counts are even) and even-numbered taps land on top,
# facing the channel; odd taps sit on a bottom strap and their met2 stub
# crosses the array.
RES = [
    ("RDIV", 10, ["DT"] + [f"RD{i}" for i in range(1, 10)] + ["V6"]),
    ("RDIVL", 2.42, ["V6", "RL1", "RL2", "RL3", "V12", "RL5", "V24", "V48", "VGND"]),
    ("RREF", 10, ["RT", "RR1", "NB"]),
]
RES_PORTS = {"RDIV": {0: "DT", 10: "V6"},
             "RDIVL": {0: "V6", 4: "V12", 6: "V24", 7: "V48", 8: "VGND"},
             "RREF": {0: "RT", 2: "NB"}}
# MIM plates: name, W, L, nx, ny, top (c0), bottom (c1)
CAP = {
    "CC0": (10, 10, 1, 1, "CT0", "VGND"),
    "CC1": (10, 20, 1, 1, "CT1", "VGND"),
    "CC2": (20, 20, 1, 1, "CT2", "VGND"),
    "CC3": (20, 20, 2, 1, "CT3", "VGND"),
    "CC4": (20, 20, 2, 2, "CT4", "VGND"),
    "CF0": (10, 10, 1, 1, "FT0", "VGND"),
    "CF1": (10, 10, 1, 1, "FT1", "VGND"),
    "CF2": (10, 20, 1, 1, "FT2", "VGND"),
    "CINT": (20, 20, 2, 2, "S", "OUT"),
    "CM": (20, 25, 1, 1, "NZ", "OUT"),
    "CVT": (10, 10, 1, 1, "VCM", "VDPWR"),
    "CVB": (20, 25, 1, 1, "VCM", "VGND"),
}
# capacitor bank columns, left to right, plates top to bottom
CAP_COLS = [["CINT", "CM", "CC1"], ["CC4", "CC3", "CVB"], ["CVT", "CC2", "CF2", "CC0", "CF0", "CF1"]]
# std cells, left to right in the top row after the PMOS (taps and fills are
# inserted automatically)
STD = [
    ("xen", "inv_1", {"A": "EN", "Y": "EN_N"}),
    ("xcg", "and2_1", {"A": "CLK", "B": "EN", "X": "CLKG"}),
    ("xcb", "inv_1", {"A": "CLKG", "Y": "CLKGB"}),
    ("xn1", "nor2_1", {"A": "CLKG", "B": "D2", "Y": "P1"}),
    ("xn2", "nor2_1", {"A": "CLKGB", "B": "D1", "Y": "P2"}),
    ("xd1", "clkdlybuf4s50_1", {"A": "P1", "X": "D1"}),
    ("xd2", "clkdlybuf4s50_1", {"A": "P2", "X": "D2"}),
    ("xp1b", "inv_1", {"A": "P1", "Y": "P1B"}),
] + [(f"xtc{i}", "and2_1", {"A": "P2", "B": f"C{i}", "X": f"TC{i}"}) for i in range(5)] + [
    ("xtf0", "and2_1", {"A": "P2", "B": "Q", "X": "TF0"}),
    ("xtf1", "and2_1", {"A": "TF0", "B": "G0", "X": "TF1"}),
    ("xtf2", "and2_1", {"A": "TF0", "B": "G1", "X": "TF2"}),
    ("xcmp", "inv_1", {"A": "CMPN", "Y": "CMP"}),
    ("xff", "dfrtp_1", {"CLK": "CLKGB", "D": "CMP", "RESET_B": "EN", "Q": "Q"}),
    ("xob", "buf_2", {"A": "Q", "X": "BIT"}),
    ("xr0n", "inv_1", {"A": "R0", "Y": "R0N"}),
    ("xr1n", "inv_1", {"A": "R1", "Y": "R1N"}),
    ("xsl0", "nor2_1", {"A": "R0", "B": "R1", "Y": "SL0"}),
    ("xsl1", "nor2_1", {"A": "R0N", "B": "R1", "Y": "SL1"}),
    ("xsl2", "nor2_1", {"A": "R0", "B": "R1N", "Y": "SL2"}),
    ("xsl3", "and2_1", {"A": "R0", "B": "R1", "X": "SL3"}),
    ("xch", "dfrtp_1", {"CLK": "P1", "D": "CHB", "RESET_B": "EN", "Q": "CH"}),
    ("xchb", "inv_1", {"A": "CH", "Y": "CHB"}),
]
# core ports and where they go at the top level
PIN_OF = {"EN": "ui_in[0]", "C0": "ui_in[1]", "C1": "ui_in[2]", "C2": "ui_in[3]",
          "C3": "ui_in[4]", "C4": "ui_in[5]", "G0": "ui_in[6]", "G1": "ui_in[7]",
          "R0": "uio_in[0]", "R1": "uio_in[1]", "CLK": "clk", "BIT": "uo_out[0]"}
CORE_PORTS = ["VDPWR", "VGND", "X"] + list(PIN_OF) + \
    sorted({n for c in CAP.values() for n in c[4:6]} - {"VDPWR", "VGND"})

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
    return [(min(r[0] for r in g), min(r[1] for r in g),
             max(r[2] for r in g), max(r[3] for r in g)) for g in groups.values()]


class Cell:
    """Geometry of a generated device cell, in its own coordinates (um)."""

    def __init__(self, name, layer="metal1"):
        self.name = name
        rects, labels = parse_mag(os.path.join(HERE, name + ".mag"))
        self.rects = rects
        lay = rects.get(layer, []) + (rects.get("viali", []) if layer == "metal1" else [])
        m = components(lay)
        self.terms = {}
        for lab, (x, y) in labels.items():
            for c in m:
                if c[0] - 1e-6 <= x <= c[2] + 1e-6 and c[1] - 1e-6 <= y <= c[3] + 1e-6:
                    self.terms[lab] = c
        self.guard = max(m, key=lambda c: c[2] - c[0]) if m else None
        allr = [r for k, v in rects.items() if k != "checkpaint" for r in v]
        self.bbox = (min(r[0] for r in allr), min(r[1] for r in allr),
                     max(r[2] for r in allr), max(r[3] for r in allr))


def shift(c, dx, dy):
    return (c[0] + dx, c[1] + dy, c[2] + dx, c[3] + dy)


# ----------------------------------------------------------------------------
# Standard-cell pin access (from the PDK LEF)
# ----------------------------------------------------------------------------
LEF = f"{PDK_ROOT}/{PDK}/libs.ref/sky130_fd_sc_hd/lef/sky130_fd_sc_hd.lef"


def lef_cell(cell):
    txt = open(LEF).read()
    m = re.search(rf"MACRO sky130_fd_sc_hd__{cell}\n(.*?)END sky130_fd_sc_hd__{cell}\n", txt, re.S)
    body = m.group(1)
    width = float(re.search(r"SIZE ([\d.]+) BY", body).group(1))
    pins, m1 = {}, []
    for pm in re.finditer(r"PIN (\w+)\n(.*?)END \1\n", body, re.S):
        name, pb = pm.groups()
        for lm in re.finditer(r"LAYER (\w+) ;(.*?)(?=LAYER|END)", pb, re.S):
            rs = [tuple(map(float, r)) for r in
                  re.findall(r"RECT ([\d.-]+) ([\d.-]+) ([\d.-]+) ([\d.-]+)", lm.group(2))]
            pins.setdefault(name, {}).setdefault(lm.group(1), []).extend(rs)
            if lm.group(1) == "met1" and name not in ("VPWR", "VGND"):
                m1 += [(name, r) for r in rs]
    obs = re.search(r"OBS\n(.*?)END\n", body, re.S)
    if obs:
        for lm in re.finditer(r"LAYER (\w+) ;(.*?)(?=LAYER|$)", obs.group(1), re.S):
            if lm.group(1) == "met1":
                m1 += [("OBS", tuple(map(float, r))) for r in
                       re.findall(r"RECT ([\d.-]+) ([\d.-]+) ([\d.-]+) ([\d.-]+)", lm.group(2))]
    return width, pins, m1


def std_access(cell):
    """Pin -> (x, y, needs_mcon): a via1 point clear of the cell's own met1."""
    width, pins, m1 = lef_cell(cell)
    out = {}
    for pin, layers in pins.items():
        if pin in ("VPWR", "VGND", "VPB", "VNB"):
            continue
        cands = []
        if "met1" in layers:            # met1 pin: via1 straight onto it
            for x1, y1, x2, y2 in layers["met1"]:
                if x2 - x1 >= 0.26 and y2 - y1 >= 0.3:
                    cands.append((s((x1 + x2) / 2), s((y1 + y2) / 2), False))
        else:
            for x1, y1, x2, y2 in layers["li1"]:
                if x2 - x1 < 0.17:
                    continue
                xc = s((x1 + x2) / 2)
                y = y1 + 0.085
                while y <= y2 - 0.085 + 1e-9:
                    cands.append((xc, s(y), True))
                    y += 0.01
        ok = []
        for x, y, mc in cands:
            pad = (x - 0.13, y - 0.16, x + 0.13, y + 0.16)
            if pad[1] < 0.38 or pad[3] > 2.34:
                continue
            clear = all(nm == pin or not touching((pad[0] - 0.14, pad[1] - 0.14,
                                                   pad[2] + 0.14, pad[3] + 0.14), r)
                        for nm, r in m1)
            if clear:
                ok.append((x, y, mc))
        if not ok:
            sys.exit(f"no access point for {cell}.{pin}")
        # prefer the middle of the cell height
        out[pin] = min(ok, key=lambda p: abs(p[1] - 1.2))
    return width, out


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


def resname(l, nx):
    return f"{P}res_xhigh_0p35_l{fmt(l)}_x{nx}"


def capname(w, l, nx, ny):
    return f"{P}mim_w{fmt(w)}_l{fmt(l)}_{nx}x{ny}"


def gen_devices():
    want = {}
    for _, w, l, *_ in PMOS:
        want[devname("p", w, l)] = ("sky130_fd_pr__pfet_01v8",
                                    f"w {w} l {l} m 1 nf 1 topc 0 botc 1 viagt 100 viagb 0")
    for _, w, l, *_ in NMOS:
        want[devname("n", w, l)] = ("sky130_fd_pr__nfet_01v8",
                                    f"w {w} l {l} m 1 nf 1 topc 1 botc 0 viagb 100 viagt 0")
    for _, l, nodes in RES:
        want[resname(l, len(nodes) - 1)] = ("sky130_fd_pr__res_xhigh_po_0p35",
                                            f"l {l} nx {len(nodes) - 1} snake 0 viagb 100 viagt 0")
    for w, l, nx, ny, *_ in CAP.values():
        want[capname(w, l, nx, ny)] = ("sky130_fd_pr__cap_mim_m3_1",
                                       f"w {w} l {l} nx {nx} ny {ny}")
    tcl = ["load __scratch -silent"]
    for i, (name, (dev, params)) in enumerate(want.items()):
        tcl += [f"box {i * 80}um 0 {i * 80}um 0",
                f"magic::gencell sky130::{dev} g{i} {params}",
                f"select cell g{i}",
                f"cellname rename [instance list celldef] {name}",
                f"load {name}", f"save {name}", "load __scratch -silent"]
    run_magic("\n".join(tcl), "devices")
    return {n: Cell(n, "metal4" if "_mim_" in n else "metal1") for n in want}


# ----------------------------------------------------------------------------
# Phase B: core cell
# ----------------------------------------------------------------------------
TRACK_PITCH = 0.8
STUB_W = 0.2
GAP = 1.0           # between device extents in a row
GAP_P = 0.5         # between PMOS (one shared n-well; cell extents include the well margin)
MIN_DX = 0.6        # min x distance between stubs of different devices
TAP_EVERY = 10.0    # um of std cells between tap cells
STD_GAP = 2.0       # PMOS row to std cells (separate n-wells)


JOG = 0.45          # met1 jog for S/D terminals too close to the gate stub


def sd_x(tm, g):
    """x of the via1 for a source/drain terminal (jogged outwards if near the gate)."""
    xc = (tm[0] + tm[2]) / 2
    xg = (g[0] + g[2]) / 2
    if abs(xc - xg) >= 0.6:
        return xc
    return tm[0] - JOG if xc < xg else tm[2] + JOG


def sd_access(t, tm, g, y, net, group):
    x = sd_x(tm, g)
    if x != (tm[0] + tm[2]) / 2:
        t.box("metal1", min(x, tm[0]), y - 0.16, max(x, tm[2]), y + 0.16)
    t.via1(x, y)
    return (x, y, net, group)


def build_core(cells, drops):
    """drops: list of (net, x, 'up'|'down'): met4 lines from a track to the core edge."""
    t = Tcl()
    stubs = []      # (x, y_from, net, group)
    inst = []       # (cellname, instname, orient, x, y)

    # ---------------- bottom row: resistors, NMOS, std cells; VGND rail at y=0
    xcur = 2.0
    row_top = 0.0
    for name, l, nodes in RES:
        nx = len(nodes) - 1
        assert nx % 2 == 0, f"{name}: odd segment count puts its far end at the bottom"
        c = cells[resname(l, nx)]
        g = c.guard
        oy = -(g[1] + g[3]) / 2
        ox = xcur - c.bbox[0]
        inst.append((c.name, name, None, ox, oy))
        straps = {}
        for i in range(nx - 1):
            end = "R2" if i % 2 == 0 else "R1"
            a = shift(c.terms[f"{end}_{i}"], ox, oy)
            b = shift(c.terms[f"{end}_{i + 1}"], ox, oy)
            ym = (a[1] + a[3]) / 2
            t.box("metal1", a[0], ym - 0.2, b[2], ym + 0.2)
            straps[i + 1] = (a, b)
        for k, net in RES_PORTS[name].items():
            if k in (0, nx):
                tm = shift(c.terms["R1_0" if k == 0 else f"R1_{nx - 1}"], ox, oy)
                xc, yv = (tm[0] + tm[2]) / 2, tm[3] - 0.16
            else:           # tap on the middle of a strap (top: even k, bottom: odd k)
                a, b = straps[k]
                xc, yv = (a[2] + b[0]) / 2, (a[1] + a[3]) / 2
            t.via1(xc, yv)
            stubs.append((xc, yv, net, name))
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
            stubs.append(sd_access(t, tm, shift(c.terms["G"], ox, oy), tm[3] - 0.16, net, name))
        tm = shift(c.terms["G"], ox, oy)
        xc, yc = (tm[0] + tm[2]) / 2, (tm[1] + tm[3]) / 2
        t.via1(xc, yc, horiz=True)
        stubs.append((xc, yc, g_, name))
        row_top = max(row_top, c.bbox[3] + oy)
        xcur = ox + c.bbox[2] + GAP

    btm_right = xcur - GAP

    # ---------------- channel tracks
    top_nets = [n for d in PMOS for n in (d[3], d[4], d[5])] + \
        [n for _, _, pins in STD for n in pins.values()] + ["VGND"]
    nets = sorted({st[2] for st in stubs} | set(top_nets) | {d[0] for d in drops} | {"VDPWR"})
    # bottom-row-only nets low, top-row-only nets high: stubs from the two rows
    # can then share x positions without their vertical spans overlapping
    nb = {}
    for st in stubs:
        nb[st[2]] = nb.get(st[2], 0) + 1
    ntop = {}
    for n in top_nets:
        ntop[n] = ntop.get(n, 0) + 1
    def rank(n):
        b, p = nb.get(n, 0), ntop.get(n, 0)
        return (p / (b + p) if b + p else 0.5, n)
    # nets dropping down (capacitors, electrode) take the lowest tracks and nets
    # going up (pins) the highest, so up and down met4 drops never overlap
    down = {d[0] for d in drops if d[2] == "down"} - {"VGND", "VDPWR"}
    up = {d[0] for d in drops if d[2] == "up"} - {"VGND", "VDPWR"} - down
    mid = [n for n in nets if n not in down | up | {"VGND", "VDPWR"}]
    order = ["VGND"] + sorted(down, key=rank) + sorted(mid, key=rank) + \
        sorted(up, key=rank) + ["VDPWR"]
    chan_lo = row_top + 1.5
    track_y = {n: chan_lo + 0.5 + i * TRACK_PITCH for i, n in enumerate(order)}
    chan_hi = chan_lo + 0.5 + (len(order) - 1) * TRACK_PITCH + 0.5

    pmos_depth = max(((cells[devname("p", w, l)].guard[1] + cells[devname("p", w, l)].guard[3]) / 2
                      - cells[devname("p", w, l)].bbox[1]) for _, w, l, *_ in PMOS)
    y_prail = chan_hi + 1.5 + pmos_depth

    # ---------------- top row (PMOS): stub x's avoid all bottom-row stubs
    def ivl(x, y, net):
        ty = track_y[net]
        return (min(y, ty) - 0.25, max(y, ty) + 0.25)

    placed = [(st[0], ivl(st[0], st[1], st[2])) for st in stubs]

    def clear(cands):
        for x, y, net in cands:
            a = ivl(x, y, net)
            for bx, b in placed:
                if abs(x - bx) < MIN_DX and a[0] < b[1] and b[0] < a[1]:
                    return False
        return True

    xcur = 2.0
    top_stubs = []
    for name, w, l, d, g_, s_ in PMOS:
        c = cells[devname("p", w, l)]
        gd = c.guard
        oy = y_prail - (gd[1] + gd[3]) / 2
        ox = xcur - c.bbox[0]
        gterm = c.terms["G"]
        rel = [(sd_x(c.terms["D"], gterm), c.terms["D"][1] + 0.16, d),
               (sd_x(c.terms["S"], gterm), c.terms["S"][1] + 0.16, s_),
               ((gterm[0] + gterm[2]) / 2, (gterm[1] + gterm[3]) / 2, g_)]
        while not clear([(ox + rx, oy + ry, n) for rx, ry, n in rel]):
            ox += 0.05
        inst.append((c.name, name, None, ox, oy))
        for lab, net in (("D", d), ("S", s_)):
            tm = shift(c.terms[lab], ox, oy)
            top_stubs.append(sd_access(t, tm, shift(c.terms["G"], ox, oy), tm[1] + 0.16, net, name))
        tm = shift(c.terms["G"], ox, oy)
        xc, yc = (tm[0] + tm[2]) / 2, (tm[1] + tm[3]) / 2
        t.via1(xc, yc, horiz=True)
        top_stubs.append((xc, yc, g_, name))
        xcur = ox + c.bbox[2] + GAP_P
    nw = [shift(cells[i[0]].bbox, i[3], i[4]) for i in inst if i[1] in {p[0] for p in PMOS}]
    t.box("nwell", min(b[0] for b in nw), min(b[1] for b in nw),
          max(b[2] for b in nw), max(b[3] for b in nw))

    # ---------------- top row, right of the PMOS: std cells hanging from the
    # VDPWR rail (their VPWR rail), abutted, taps every TAP_EVERY um; a fill
    # cell is inserted wherever a cell's stubs would hit a bottom-row stub
    xcur = s(xcur + STD_GAP)        # on grid, so cell-relative pin points stay on grid
    y0 = s(y_prail - 2.72)
    acc = {}
    since_tap = TAP_EVERY
    ntap = nfill = 0

    def put(cell, name, x):
        inst.append((f"sky130_fd_sc_hd__{cell}", name, None, x, y0))

    def fill():
        nonlocal xcur, since_tap, nfill
        put("fill_1", f"xfill{nfill}", xcur)
        nfill += 1
        xcur += 0.46
        since_tap += 0.46

    def tap(rail_stub):
        nonlocal xcur, since_tap, ntap
        while rail_stub and not clear([(xcur + 0.23, y0, "VGND")]):
            fill()
        put("tapvpwrvgnd_1", f"xtap{ntap}", xcur)
        if rail_stub:       # std-cell VGND rail down to the VGND track
            t.via1(xcur + 0.23, y0)
            top_stubs.append((xcur + 0.23, y0, "VGND", "std"))
        ntap += 1
        xcur += 0.46
        since_tap = 0.0

    for name, cell, pins in STD:
        if cell not in acc:
            acc[cell] = std_access(cell)
        width, pts = acc[cell]

        def cand():
            return [(xcur + pts[p][0], y0 + pts[p][1], n) for p, n in pins.items()]
        while True:
            if since_tap + width > TAP_EVERY:
                tap(ntap == 0)
            if clear(cand()):
                break
            fill()
        put(cell, name, xcur)
        for pin, net in pins.items():
            px, py, mc = pts[pin]
            x, y = xcur + px, y0 + py
            if mc:
                t.mcon(x, y)
            t.via1(x, y)
            top_stubs.append((x, y, net, "std"))
        xcur += width
        since_tap += width
    tap(False)
    top_right = xcur
    stubs += top_stubs

    # ---------------- rails and rail-to-track straps
    gh = cells[devname("n", 2, 2)].guard
    hh = (gh[3] - gh[1]) / 2
    t.box("metal1", 0.3, -hh, btm_right, hh)                 # VGND (NMOS bulk)
    gp = cells[devname("p", 4, 1)].guard
    hp = (gp[3] - gp[1]) / 2
    t.box("metal1", 0.3, y_prail - hp, top_right, y_prail + hp)   # VDPWR
    t.via1(0.7, 0.0)
    stubs.append((0.7, 0.0, "VGND", "rail"))
    t.via1(1.3, y_prail)
    stubs.append((1.3, y_prail, "VDPWR", "rail"))

    # ---------------- sanity: stubs that are close in x must not overlap in y
    xs = sorted(stubs)
    for i, a in enumerate(xs):
        for b in xs[i + 1:]:
            if b[0] - a[0] >= MIN_DX:
                break
            if a[2] == b[2]:
                continue
            lim = MIN_DX if a[3] != b[3] else 0.4
            ia, ib = ivl(a[0], a[1], a[2]), ivl(b[0], b[1], b[2])
            if b[0] - a[0] < lim - 1e-6 and ia[0] < ib[1] and ib[0] < ia[1]:
                sys.exit(f"stub conflict: {a} vs {b}")

    # ---------------- stubs, vias and tracks
    span = {}
    for x, y, net, _ in stubs:
        ty = track_y[net]
        t.box("metal2", x - STUB_W / 2, min(y, ty), x + STUB_W / 2, max(y, ty))
        t.via2(x, ty)
        lo, hi = span.get(net, (x, x))
        span[net] = (min(lo, x), max(hi, x))
    # ---------------- met4 drops to the core edge
    core_lo = min(-hh - 1.0, min(i[4] + cells[i[0]].bbox[1] for i in inst if i[0] in cells) - 0.5)
    core_hi = y_prail + hp + 1.0

    def dspan(d):
        ty = track_y[d[0]]
        return (core_lo, ty + 0.3) if d[2] == "down" else (ty - 0.3, core_hi)
    for i, a in enumerate(drops):
        for b in drops[i + 1:]:
            if a[0] != b[0] and abs(a[1] - b[1]) < 0.7 - 1e-6:
                sa, sb = dspan(a), dspan(b)
                if sa[0] < sb[1] and sb[0] < sa[1]:
                    sys.exit(f"met4 drops collide: {a} {b}")
    for net, x, way in drops:
        ty = track_y[net]
        t.via3(x, ty)
        if way == "down":
            t.box("metal4", x - 0.2, core_lo, x + 0.2, ty)
        else:
            t.box("metal4", x - 0.2, ty, x + 0.2, core_hi)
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
        t.raw(f"port class {'output' if net == 'BIT' else 'input' if net in PIN_OF else 'bidirectional'}")

    tcl = [f"load {CORE} -silent", "snap internal"]
    for cell, name, orient, x, y in inst:
        o = f" {orient}" if orient else ""
        tcl.append(f"getcell {cell}{o} child 0 0 parent {s(x)}um {s(y)}um")
        tcl.append(f"identify {name}")
    tcl.append(t.flush())
    tcl += ["select clear", f"save {CORE}"]
    run_magic("\n".join(tcl), "core")
    return {"track_y": track_y, "span": span, "lo": core_lo, "hi": core_hi,
            "width": max(btm_right, top_right), "rows": (btm_right, top_right)}


# ----------------------------------------------------------------------------
# Phase C: capacitor bank
# ----------------------------------------------------------------------------
CAP_VGAP = 2.2      # between plates in a column (room for the met4 straps)
CORRIDOR = 2.0      # per top-plate riser in a column's left corridor (wide: less coupling)
COL_GAP = 1.5
STRAP = 0.5         # met4 strap width; straps sit 0.3 um outside the cell


def plate_geom(c):
    """Top-plate regions (mimcapcontact) and bottom-plate strips (met4 C2) of a MIM cell."""
    tops = c.rects.get("mimcapcontact", [])
    lab = parse_mag(os.path.join(HERE, c.name + ".mag"))[1]
    m4 = components(c.rects.get("metal4", []) + tops)
    strips = [r for r in m4 if any(r[0] <= x <= r[2] and r[1] <= y <= r[3]
                                   for k, (x, y) in lab.items() if k.startswith("C2"))]
    return tops, strips


def build_caps(cells):
    """MIM bank. Returns riser x positions per net (bank coords), top y and width."""
    t = Tcl()
    inst = []
    tops_out = []       # (net, x): met4 risers ending at the bank top
    cols = []
    height = 0.0
    for col in CAP_COLS:
        cs = [cells[capname(*CAP[n][:4])] for n in col]
        width = max(c.bbox[2] - c.bbox[0] for c in cs)
        hcol = sum(c.bbox[3] - c.bbox[1] for c in cs) + (CAP_VGAP + 1.0) * len(col)
        height = max(height, hcol)
        cols.append((col, cs, width))
    top_y = height + 2.0
    x0 = 0.0
    for col, cs, width in cols:
        ncorr = len(col) - 1
        xr = x0 + ncorr * CORRIDOR + 0.6 + width
        y = top_y - 1.0
        prev = None             # (net, y_low of its right strip)
        for k, (name, c) in enumerate(zip(col, cs)):
            w, l, nx, ny, topn, botn = CAP[name]
            ox = xr - c.bbox[2]
            oy = y - c.bbox[3]
            inst.append((c.name, name, ox, oy))
            plates, strips = plate_geom(c)
            plates = [shift(r, ox, oy) for r in plates]
            strips = [shift(r, ox, oy) for r in strips]
            btop, bbot = oy + c.bbox[3], oy + c.bbox[1]
            # top plates: a tab from each plate's top edge up to a strap above the cell
            ys = btop + 0.3
            xs = []
            for r in plates:
                if r[3] < max(p[3] for p in plates) - 1e-6:
                    continue            # lower row of an array: joined inside the cell
                xm = (r[0] + r[2]) / 2
                t.box("metal4", xm - 0.3, r[3], xm + 0.3, ys + STRAP)
                xs.append(xm)
            t.box("metal4", min(xs) - 0.3, ys, max(xs) + 0.3, ys + STRAP)
            # bottom plates: join all strips with a strap below the cell
            rs = max(strips, key=lambda r: r[2])        # rightmost strip
            if len(strips) > 1:
                yb = bbot - 0.3
                for r in strips:
                    t.box("metal4", r[0], yb - STRAP, r[2], r[1])
                t.box("metal4", min(r[0] for r in strips), yb - STRAP, rs[2], yb)
                strip_lo = yb - STRAP
            else:
                strip_lo = rs[1]
            # top-plate net out to the bank top
            if k == 0:
                xt = min(xs)
                t.box("metal4", xt - 0.3, ys, xt + 0.3, top_y + 1.0)
            else:
                xt = x0 + 0.3 + (ncorr - k) * CORRIDOR     # upper plates use inner lanes
                t.box("metal4", xt - 0.2, ys, min(xs), ys + STRAP)
                t.box("metal4", xt - 0.2, ys, xt + 0.2, top_y + 1.0)
            tops_out.append((topn, xt))
            # bottom-plate net: merge with the plate above (same net), or go up
            line = (rs[2] - 0.5, rs[2])
            if prev and prev[0] == botn:
                t.box("metal4", line[0], rs[3], line[1], prev[1])
            elif k == 0 and botn != "VGND":
                t.box("metal4", line[0], rs[3], line[1], top_y + 1.0)
                tops_out.append((botn, (line[0] + line[1]) / 2))
            elif botn != "VGND":
                sys.exit(f"{name}: cannot route bottom plate {botn}")
            prev = (botn, strip_lo)
            y = bbot - CAP_VGAP - 1.0
        if prev[0] == "VGND":
            t.box("metal4", xr - 0.5, 0.0, xr, prev[1])
        else:
            sys.exit(f"column {col}: lowest plate must be grounded")
        x0 = xr + COL_GAP
    width = x0 - COL_GAP
    # ground bus along the bottom
    t.box("metal4", 0.0, -0.6, width, 0.6)
    t.raw("box 0um -0.6um 1um 0.6um")
    t.raw("label VGND FreeSans 0.2u -metal4")
    t.raw("port make")
    risers = {}
    for net, x in tops_out:
        t.raw(f"box {s(x - 0.2)}um {s(top_y + 0.6)}um {s(x + 0.2)}um {s(top_y + 1.0)}um")
        t.raw(f"label {net} FreeSans 0.2u -metal4")
        t.raw("port make")
        risers.setdefault(net, []).append(x)
    tcl = [f"load {CAPS} -silent", "snap internal"]
    for cell, name, x, y in inst:
        tcl.append(f"getcell {cell} child 0 0 parent {s(x)}um {s(y)}um")
        tcl.append(f"identify {name}")
    tcl.append(t.flush())
    tcl += ["select clear", f"save {CAPS}"]
    run_magic("\n".join(tcl), "caps")
    return {"risers": risers, "top": top_y + 1.0, "width": width}


# ----------------------------------------------------------------------------
# Top cell
# ----------------------------------------------------------------------------
TILE_DEF = "tt_analog_1x2.def"
TIE_Y = 205.0       # tie-off row (VGND rail centre)
STRIPES = {"VDPWR": 1.0, "VGND": 4.0}
STRIPE_W = 2.0
CAPS_ORIGIN = (7.5, 6.0)
CORE_X = 7.0
X_RISER = 157.0     # electrode line from the core down to ua[0]


def def_pins():
    pins = {}
    txt = open(os.path.join(HERE, TILE_DEF)).read()
    for m in re.finditer(r"- (\S+) \+ NET .*?LAYER \S+ \( (-?\d+) (-?\d+) \) \( (-?\d+) (-?\d+) \)"
                         r"\s+\+ PLACED \( (\d+) (\d+) \)", txt, re.S):
        n, x1, y1, x2, y2, px, py = m.groups()
        pins[n] = ((int(px) + int(x1)) / 1000, (int(py) + int(y1)) / 1000,
                   (int(px) + int(x2)) / 1000, (int(py) + int(y2)) / 1000)
    return pins


def pin_x(pins, n):
    p = pins[n]
    return (p[0] + p[2]) / 2


def build_top(cells):
    pins = def_pins()
    caps = build_caps(cells)
    # bank x offset: cap risers clear of the electrode line, and the VDPWR riser
    # (VDPWR has the top track, above the pin nets) clear of the pin lines
    pinx = [pin_x(pins, p) for p in PIN_OF.values()]
    rx = [x for xs in caps["risers"].values() for x in xs]
    vx = caps["risers"].get("VDPWR", [])
    cy0 = CAPS_ORIGIN[1]
    for k in range(400):
        cx0 = CAPS_ORIGIN[0] + 0.05 * k
        if all(abs(cx0 + x - X_RISER) >= 0.75 for x in rx) and \
                all(abs(cx0 + x - f) >= 0.75 for x in vx for f in pinx):
            break
    else:
        sys.exit("no capacitor bank position clears the pin lines")
    if cx0 + caps["width"] > X_RISER - 1.5:
        sys.exit("capacitor bank too wide")
    # drops in core coordinates: caps (down) and pins (up), electrode (down, right)
    drops = []
    for net, xs in caps["risers"].items():
        drops.append((net, cx0 + xs[0] - CORE_X, "down"))
        for extra in xs[1:]:
            drops.append((net, cx0 + extra - CORE_X, "down"))
    for net, pin in PIN_OF.items():
        drops.append((net, pin_x(pins, pin) - CORE_X, "up"))
    drops.append(("X", X_RISER - CORE_X, "down"))
    core = build_core(cells, drops)
    core_y = cy0 + caps["top"] + 3.0 - core["lo"]

    t = Tcl()
    tcl = [f"def read {TILE_DEF}", f"cellname rename tt_um_template {TOP}",
           f"load {TOP}", "snap internal"]
    for net, x in STRIPES.items():
        tcl += [f"box {x}um 5um {x + STRIPE_W}um 220.76um", "paint met4",
                f"label {net} FreeSans 0.25u -met4", "port make",
                f"port use {'ground' if net == 'VGND' else 'power'}",
                "port class bidirectional", "port connections n s e w"]
    sx = {n: x + STRIPE_W / 2 for n, x in STRIPES.items()}
    tcl.append(f"getcell {CAPS} child 0 0 parent {cx0}um {cy0}um")
    tcl.append("identify caps")
    tcl.append(f"getcell {CORE} child 0 0 parent {CORE_X}um {s(core_y)}um")
    tcl.append("identify core")
    ty = {n: y + core_y for n, y in core["track_y"].items()}
    span = {n: (a + CORE_X, b + CORE_X) for n, (a, b) in core["span"].items()}
    lo_abs = core_y + core["lo"]
    hi_abs = core_y + core["hi"]

    # cap risers up to the core's met4 drops
    for net, xs in caps["risers"].items():
        for x in xs:
            t.box("metal4", cx0 + x - 0.2, cy0 + caps["top"] - 0.4, cx0 + x + 0.2, lo_abs + 0.4)
    # cap-bank ground bus onto the VGND stripe
    t.box("metal4", STRIPES["VGND"], cy0 - 0.6, cx0, cy0 + 0.6)
    # power: tracks left onto the stripes
    for net in ("VDPWR", "VGND"):
        t.box("metal3", sx[net] - 0.3, ty[net] - 0.2, span[net][0] + 0.3, ty[net] + 0.2)
        t.via3(sx[net], ty[net])
    # signals up to the top pins
    for net, pin in PIN_OF.items():
        x = pin_x(pins, pin)
        t.box("metal4", x - 0.2, hi_abs - 0.4, x + 0.2, TIE_Y - 1.0)
        t.box("metal4", x - 0.15, TIE_Y - 1.0, x + 0.15, pins[pin][3])
    # electrode down to ua[0]
    xp = pin_x(pins, "ua[0]")
    t.box("metal4", X_RISER - 0.2, 2.0, X_RISER + 0.2, lo_abs + 0.4)
    t.box("metal4", xp - 0.45, 1.6, X_RISER + 0.2, 2.4)
    t.box("metal4", pins["ua[0]"][0], pins["ua[0]"][1], pins["ua[0]"][2], 2.0)

    # tie-off row: one conb_1 under each unused output pin
    tied = [f"uio_oe[{i}]" for i in range(7, -1, -1)] + \
           [f"uio_out[{i}]" for i in range(7, -1, -1)] + [f"uo_out[{i}]" for i in range(7, 0, -1)]
    tied.sort(key=lambda n: pin_x(pins, n))
    x0 = pin_x(pins, tied[0]) - 1.035 - 0.46
    tcl.append(f"getcell sky130_fd_sc_hd__tapvpwrvgnd_1 child 0 0 parent {s(x0)}um {TIE_Y}um")
    tcl.append("identify ttap0")
    for k, pin in enumerate(tied):
        px = pin_x(pins, pin)
        xc = px - 1.035
        for cell, off, nm in (("conb_1", 0.0, f"xtie{k}"), ("tapvpwrvgnd_1", 1.38, f"ttap{k + 1}"),
                              ("fill_2", 1.84, f"tfill{k}")):
            if cell == "fill_2" and k == len(tied) - 1:
                continue
            tcl.append(f"getcell sky130_fd_sc_hd__{cell} child 0 0 parent {s(xc + off)}um {TIE_Y}um")
            tcl.append(f"identify {nm}")
        y = TIE_Y
        t.box("metal1", px - 0.13, y + 1.05, px + 0.13, y + 2.05)
        t.centred("mcon", px, y + 1.2, 0.17, 0.17, cut=True)
        t.via1(px, y + 1.85)
        t.box("metal2", px - 0.13, y + 1.85, px + 0.13, y + 2.6)
        t.via2(px, y + 2.6)
        t.box("metal3", px - 0.2, y + 2.6, px + 0.2, y + 3.3)
        t.via3(px, y + 3.3)
        t.box("metal4", px - 0.15, y + 3.3, px + 0.15, pins[pin][3])
    x1 = pin_x(pins, tied[-1]) - 1.035 + 1.84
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
    print(f"core: x {CORE_X} .. {CORE_X + core['width']:.1f}, y {lo_abs:.1f} .. {hi_abs:.1f}; "
          f"rows {core['rows'][0]:.1f} / {core['rows'][1]:.1f} um; "
          f"caps: {caps['width']:.1f} x {caps['top']:.1f} um")
    if hi_abs > TIE_Y - 2 or CORE_X + core["width"] > X_RISER - 1.5:
        sys.exit("core does not fit")


def main():
    for f in os.listdir(HERE):
        if (f.startswith(P) and f.endswith(".mag")) or f == f"{TOP}.mag":
            os.remove(os.path.join(HERE, f))
    cells = gen_devices()
    build_top(cells)
    print(f"layout written: {CORE}.mag, {CAPS}.mag, {TOP}.mag")


if __name__ == "__main__":
    main()
