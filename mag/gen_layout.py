#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
"""Scripted layout for tt_um_mikro_design_captouch (SKY130, magic).

Builds, in this directory:
  captouch_*.mag                     device cells (magic sky130 PCells, renamed)
  captouch_sdm_core.mag              the modulator: one block (about 120 x 121 um)
                                     holding every device, capacitor and wire
  tt_um_mikro_design_captouch.mag    TT 1x2 analog tile: pins, power stripes, the
                                     block in the top right corner, tie-off row

Netlist source of truth: ../xschem/captouch_sdm.sch (checked by `make lvs`).

Floorplan of the block, bottom to top:
  floor: the VCM divider and RREF (xhigh_po arrays); CMB and CM above RREF and
         CINT beside them, over silicon of their own (their bottom plates are
         OUT)
  NMOS row; main routing channel; PMOS row
  std cells: row A over the PMOS row, the digital routing channel, row B
  the pins arrive on met4 at via stacks along the top edge
The other capacitors (bottom plates on VGND; CVT's on VDPWR, at the top of its
column) hang in columns from the top over the rows and channels: the rows use
only li and met1, the channels met1 and met2, the plates met3 and up. The
grounded plates shield what is under them.

Routing (correct by construction, then verified by DRC/LVS):
  every device terminal, resistor tap, capacitor plate (through a via stack in
  the gap next to it) and pin gets a vertical met2 stub to a met1 track of its
  net in one of the two channels; nets used on both sides of the PMOS row have
  a track in each channel and a met2 feedthrough between them. Two stubs may
  share an x position only if their vertical spans do not overlap; nets whose
  spans along a channel do not overlap share a track. The comparator nets keep
  SEP_DX / SEP_TRACKS away from the switched-capacitor nodes. The generator
  checks all of this and refuses to write a layout that violates it.
  Bottom plates on VGND: met4 lines down the right edge of each column onto
  the NMOS row's VGND rail. Power: both channels' VGND and VDPWR tracks join on
  met4 at the block's left edge; straps run from there to the stripes.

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
P = "captouch_"

# ----------------------------------------------------------------------------
# Netlist (must match xschem/captouch_sdm.sch)
# ----------------------------------------------------------------------------
# name, W, L, D, G, S   (bulk: PMOS -> VDPWR, NMOS -> VGND via the row rails)
PMOS = [
    ("MPEN", 2, 0.5, "RT", "EN_N", "VDPWR"),
    ("MPB0", 2, 1, "PB", "PB", "VDPWR"),
    ("MPOFF", 0.42, 1, "PB", "EN", "VDPWR"),
    ("MPDV", 2, 0.5, "DT", "EN_N", "VDPWR"),
    ("MP5", 8, 1, "TAIL", "PB", "VDPWR"),
    # RANGE 2/3 boost (R1N low): half again the tail and the OUT pull-up current
    ("MP5B", 4, 1, "TAIL", "PB", "P5S"),
    ("MS5", 1, 0.15, "P5S", "R1N", "VDPWR"),
    ("MP1", 8, 2, "N1", "GP1", "TAIL"),
    ("MP2", 8, 2, "N2", "GP2", "TAIL"),
    ("MP7", 8, 1, "OUT", "PB", "VDPWR"),
    ("MP7B", 4, 1, "OUT", "PB", "P7S"),
    ("MS7", 1, 0.15, "P7S", "R1N", "VDPWR"),
    ("MCP", 0.42, 2, "CMPN", "OUT", "VDPWR"),
# COMP / GAIN precharge switches: L 0.5, not 0.15. Off in phi2 with about 1.7 V
# across them, at L 0.15 they leak ~20 nA into S at ff / 85 C (baseline -0.15
# of full scale at 250 kHz, -0.5 at 62.5 kHz); at L 0.5 the shift is gone.
] + [(f"MPC{i}", 0.84, 0.5, f"CT{i}", "P1B", "VDPWR") for i in range(5)] + \
    [(f"MPF{i}", 0.84, 0.5, f"FT{i}", "P1B", "VDPWR") for i in range(3)]
NMOS = [
    ("MNB0", 2, 2, "NB", "NB", "VGND"),
    ("MNOFF", 0.42, 1, "NB", "EN_N", "VGND"),
    ("MNB1", 3, 2, "PB", "NB", "VGND"),
    ("MN3", 4, 2, "N1", "NG", "VGND"),
    ("MN4", 4, 2, "N2", "NG", "VGND"),
    ("MN6", 8, 2, "OUT", "N2X", "VGND"),
    ("MNZ", 1, 1, "NZ", "VDPWR", "N2X"),
    ("MNOUT", 0.42, 1, "OUT", "EN_N", "VGND"),
    ("MNSOFF", 0.42, 1, "S", "EN_N", "VGND"),
    # Miller capacitor split: CMB joins CM at RANGE 0/1, floats on OUT at RANGE 2/3
    ("MNCM", 0.84, 0.15, "NZ", "R1N", "CMB"),
    ("MXD", 4, 0.15, "X", "P1", "VGND"),
    ("MXT", 4, 0.15, "X", "P2", "S"),
    ("MR0", 1, 0.5, "V6", "SL0", "VCM"),
    ("MR1", 1, 0.5, "V12", "SL1", "VCM"),
    ("MR2", 1, 0.5, "V24", "SL2", "VCM"),
    ("MR3", 1, 0.5, "V48", "SL3", "VCM"),
    # comparator NMOS here, not next to MNZ: there its CMPN stub rose under the
    # GAIN precharge switches (1.1 fF to FT0, see SEP_DX)
    ("MCN", 0.42, 2, "CMPN", "OUT", "VGND"),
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
# xhigh_po chains: name, width, segment L, nodes (segments + 1). Arrays are
# generated as parallel segments (snake 0; the snake option trips rpm.1) and
# chained in series here with met1 straps, alternating bottom/top. Both ends
# (segment counts are even) and even-numbered taps land on top; odd taps sit
# on a bottom strap and their met2 line crosses the array.
# Core (bottom row): the bias reference, 24 x L 10 (about 1.77 Mohm, 0.67 uA).
RES = [
    ("RREF", "0p35", 10, ["RT"] + [f"RR{i}" for i in range(1, 24)] + ["NB"]),
]
RES_PORTS = {"RREF": {0: "RT", 24: "NB"}}
# VCM divider (under the capacitor bank). The tap ratio sets the gain at the
# wide RANGEs, so it is built for matching: the lower chain is 8 identical
# W 2.85 x L 30 units (sigma 0.5 % each in the PDK's mismatch model, about
# 1/sqrt(area)), the upper chain 40 units of resistance in W 0.69.
DIV = [
    ("RDIV", "0p69", 34.1, ["DT"] + [f"RD{i}" for i in range(1, 8)] + ["V6"]),
    ("RDIVL", "2p85", 30, ["V6", "RL1", "RL2", "RL3", "V12", "RL5", "V24", "V48", "VGND"]),
]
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
    "CM": (20, 8, 1, 1, "NZ", "OUT"),
    "CMB": (20, 15, 1, 1, "CMB", "OUT"),
    "CVT": (10, 10, 1, 1, "VCM", "VDPWR"),
    "CVB": (20, 25, 1, 1, "VCM", "VGND"),
}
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
DIV_TAPS = ["DT", "V6", "V12", "V24", "V48"]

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
        # snap the centre first: with an off-grid centre both edges round
        # inwards and a 0.26 um via comes out 0.255 um
        x, y = s(x), s(y)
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


def resname(w, l, nx):
    return f"{P}res_xhigh_{w}_l{fmt(l)}_x{nx}"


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
    for _, w, l, nodes in RES + DIV:
        want[resname(w, l, len(nodes) - 1)] = (f"sky130_fd_pr__res_xhigh_po_{w}",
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
# Phase B: the modulator block (one cell holding every device, capacitor and wire)
# ----------------------------------------------------------------------------
TRACK_PITCH = 0.8
TRACK_W = 0.37      # met1 track: a via1 (0.26) with 0.055 enclosure
STUB_W = 0.2        # met2 stub
EXIT_W = 1.0        # met4 strap carrying the electrode out of the block
EXIT_CUT = 0.3      # via cuts at +- this from the strap centre
ELEC_W = 1.0        # met4 line from the block down to ua[0]
GAP = 0.3           # between NMOS device extents (guard-ring p+ implants 0.41 um apart; MR_psdm.SP.1 0.38)
GAP_P = 0.5         # between PMOS (one shared n-well; cell extents include the well margin)
MIN_DX = 0.6        # min x distance between stubs of different devices
SAME_DX = 0.4       # ... of the same group (std cells, capacitor stacks, resistor taps)
# The comparator node CMPN (and CMP after it) switches inside phi2, at a time set by
# the integrator state. A wire of it running next to a node that sits on S in phi2
# couples a pattern-dependent charge into the integrator: 1.1 fF between CMPN and
# FT0 (parallel met2 stubs 0.7 um apart over 20 um) bent the extracted transfer
# curve by 6e-4 of full scale, a 2nd harmonic at -59 dBc in the sine test
# (-114 dBc with that one coupling removed). Such pairs keep SEP_DX apart wherever
# their stubs overlap in y, and SEP_TRACKS track pitches apart wherever their
# tracks overlap in x (widened by SEP_DX); the wires between them then shield.
AGGRESSORS = {"CMPN", "CMP"}
VICTIMS = {f"CT{i}" for i in range(5)} | {f"FT{i}" for i in range(3)} | {"S", "X"}
SEP_DX = 3.0
SEP_TRACKS = 4
TRACK_SPACE = 1.1   # between the spans of two nets sharing a track (ends stick out 0.3)
TAP_EVERY = 10.0    # um of std cells between tap cells
STD_DX = 0.4        # min x distance between std-cell stubs of different nets (met2 pads)
STD_LIFT = 0.6      # PMOS rail to the VPWR edge of the std rows above it
STD_X0 = 40.0       # std rows start this far right of the block's left edge
JOG = 0.45          # met1 jog for S/D terminals too close to the gate stub
RES_GAP = 1.0       # between resistor arrays

# device order in the rows, left to right: the OTA next to the OUT capacitors,
# the electrode switches at the right end, next to the electrode exit
NMOS_ORDER = ["MCHA1", "MCHB1", "MCHA2", "MCHB2", "MCHAM", "MCHBM", "MCHAO", "MCHBO",
              "MN3", "MN4", "MN6", "MNZ", "MNCM", "MNOUT", "MCN",
              "MNB0", "MNOFF", "MNB1", "MR0", "MR1", "MR2", "MR3", "MNSOFF"] + \
    [f"MNC{i}" for i in range(5)] + [f"MNF{i}" for i in range(3)] + ["MXT", "MXD"]
PMOS_ORDER = ["MP1", "MP2", "MP5", "MP5B", "MS5", "MP7", "MP7B", "MS7", "MCP",
              "MPB0", "MPOFF", "MPEN", "MPDV"] + [f"MPC{i}" for i in range(5)] + \
    [f"MPF{i}" for i in range(3)]
assert sorted(NMOS_ORDER) == sorted(d[0] for d in NMOS)
assert sorted(PMOS_ORDER) == sorted(d[0] for d in PMOS)

# MIM capacitors. The OUT column (bottom plates on OUT) sits left of the core over
# empty silicon: CINT on top, CMB and CM side by side under it. The other columns
# sit over the core, top to bottom; their bottom plates are on VGND (CVT's, on
# VDPWR, only at the top of a column) and shield the rows under them.
OUT_CAPS = ("CINT", "CMB", "CM")
LEFT_COLS = [["CVB", "CC2", "CF2"], ["CVT", "CC1", "CC0", "CF0", "CF1"]]  # from the left edge
RIGHT_COLS = [["CC4", "CC3"]]                                        # over CINT
CAP_VGAP = 3.2      # between plates in a column: straps and a via stack fit in it
STRAP = 0.5         # met4 strap width
STRAP_DY = 1.35     # top-plate strap above its plate; the stack sits on it
STACK_PITCH = 0.6   # stacks in the gap left of a column
CLEAR = 0.5         # a stack's met3 pad to a cell's met3, a column to the next gap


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


def plate_geom(c):
    """Top-plate regions (mimcapcontact) and bottom-plate strips (met4 C2) of a MIM cell."""
    tops = c.rects.get("mimcapcontact", [])
    lab = parse_mag(os.path.join(HERE, c.name + ".mag"))[1]
    m4 = components(c.rects.get("metal4", []) + tops)
    strips = [r for r in m4 if any(r[0] <= x <= r[2] and r[1] <= y <= r[3]
                                   for k, (x, y) in lab.items() if k.startswith("C2"))]
    return tops, strips


def div_chain(c, ox, oy, nodes):
    """Series straps of one placed array and the position of every node:
    {k: (x, y)} (end nodes on their top terminal, inner nodes on their strap)."""
    nx = len(nodes) - 1
    straps, pos = [], {}
    for i in range(nx - 1):
        end = "R2" if i % 2 == 0 else "R1"
        a = shift(c.terms[f"{end}_{i}"], ox, oy)
        b = shift(c.terms[f"{end}_{i + 1}"], ox, oy)
        ym = (a[1] + a[3]) / 2
        straps.append((a[0], ym - 0.2, b[2], ym + 0.2))
        pos[i + 1] = ((a[2] + b[0]) / 2, ym)
    for k, term in ((0, "R1_0"), (nx, f"R1_{nx - 1}")):
        tm = shift(c.terms[term], ox, oy)
        pos[k] = ((tm[0] + tm[2]) / 2, tm[3] - 0.16)
    return straps, pos



def mim(cells, name):
    w, l, nx, ny, _, _ = CAP[name]
    return cells[capname(w, l, nx, ny)]


def stack(t, x, y):
    """met4 down to met2; the met2 stub continues from here."""
    t.via3(x, y)
    t.via2(x, y)
    t.centred("metal3", x, y, 0.5, 0.5)       # met3.6: 0.24 um2


def put_plate(t, inst, c, name, xr, ytop):
    """MIM cell with its right edge at xr and its top at ytop: top-plate tabs up
    to the strap line above the cell, bottom-plate strips joined below it."""
    ox, oy = xr - c.bbox[2], ytop - c.bbox[3]
    inst.append((c.name, name, None, ox, oy))
    plates, strips = plate_geom(c)
    plates = [shift(r, ox, oy) for r in plates]
    strips = [shift(r, ox, oy) for r in strips]
    bbot = oy + c.bbox[1]
    ys = ytop + STRAP_DY
    xs = []
    for r in plates:
        if r[3] < max(p[3] for p in plates) - 1e-6:
            continue        # lower row of an array: joined inside the cell
        xm = (r[0] + r[2]) / 2
        t.box("metal4", xm - 0.3, r[3], xm + 0.3, ys + STRAP)
        xs.append(xm)
    rs = max(strips, key=lambda r: r[2])
    strip_lo = rs[1]
    if len(strips) > 1:
        yb = bbot - 0.3
        for r in strips:
            t.box("metal4", r[0], yb - STRAP, r[2], r[1])
        t.box("metal4", min(r[0] for r in strips), yb - STRAP, rs[2], yb)
        strip_lo = yb - STRAP
    return {"xs": xs, "ys": ys, "rs": rs, "strip_lo": strip_lo, "btop": ytop,
            "bbot": bbot, "left": ox + c.bbox[0]}


def top_strap(t, p, xst):
    """Strap from the plate's tabs to a via stack at xst; returns the stack's y."""
    xs = p["xs"] + [xst]
    t.box("metal4", min(xs) - 0.3, p["ys"], max(xs) + 0.3, p["ys"] + STRAP)
    y = p["ys"] + STRAP / 2
    stack(t, xst, y)
    return y


def gnd_column(t, inst, cells, col, x, plate_top, fixed):
    """A column of plates hanging from plate_top, their stacks in the gap that
    starts at x. Returns its right edge (the met4 VGND line) and the lowest y of
    that line."""
    cs = [mim(cells, n) for n in col]
    xst = [x + 0.2 + i * STACK_PITCH for i in range(len(col))]
    xr = xst[-1] + 0.2 + CLEAR + max(c.bbox[2] - c.bbox[0] for c in cs)
    y = plate_top
    prev = None
    for k, (name, c) in enumerate(zip(col, cs)):
        topn, botn = CAP[name][4:6]
        p = put_plate(t, inst, c, name, xr, y)
        fixed.append((xst[k], top_strap(t, p, xst[k]), topn))
        rs = p["rs"]
        if botn == "VGND":
            if prev and prev[0] == "VGND":
                t.box("metal4", xr - 0.5, rs[3], xr, prev[1])
        elif k == 0:        # up to a stack above the cell, on the right
            xv, yv = (rs[0] + rs[2]) / 2, p["ys"] + STRAP / 2
            t.box("metal4", rs[0], rs[3], rs[2], yv + 0.25)
            stack(t, xv, yv)
            fixed.append((xv, yv, botn))
        else:
            sys.exit(f"{name}: bottom plate on {botn} below the top of its column")
        prev = (botn, p["strip_lo"])
        y = p["bbot"] - CAP_VGAP
    if prev[0] != "VGND":
        sys.exit(f"column {col}: lowest plate must be grounded")
    return xr, prev[1]


def col_height(cells, col):
    cs = [mim(cells, n) for n in col]
    return sum(c.bbox[3] - c.bbox[1] for c in cs) + CAP_VGAP * (len(cs) - 1)


def out_caps(t, inst, cells, rref, fixed):
    """CMB and CM above RREF, CINT right of them on the block's floor: their
    bottom plates (OUT) sit over silicon of their own. Returns CINT's extent."""
    ci, cb, cm = (mim(cells, n) for n in OUT_CAPS)
    xl = rref[0]
    xr = xl + cb.bbox[2] - cb.bbox[0]
    pb = put_plate(t, inst, cb, "CMB", xr, rref[3] + 0.8 + cb.bbox[3] - cb.bbox[1])
    pm = put_plate(t, inst, cm, "CM", xr, pb["bbot"] + cb.bbox[3] - cb.bbox[1] + CAP_VGAP + cm.bbox[3] - cm.bbox[1])
    fixed.append((xl + 1.0, top_strap(t, pb, xl + 1.0), CAP["CMB"][4]))
    fixed.append((xl + 1.7, top_strap(t, pm, xl + 1.7), CAP["CM"][4]))
    # bottom plates: CMB's strip up to CM's, CM's up to a stack above CM
    t.box("metal4", xr - 0.5, pb["rs"][3], xr, pm["rs"][1])
    yv = pm["ys"] + STRAP / 2
    t.box("metal4", pm["rs"][0], pm["rs"][3], pm["rs"][2], yv + 0.25)
    stack(t, xr - 0.25, yv)
    fixed.append((xr - 0.25, yv, "OUT"))
    # CINT
    x0 = xr + 1.5
    pc = put_plate(t, inst, ci, "CINT", x0 + ci.bbox[2] - ci.bbox[0], 0.9 + ci.bbox[3] - ci.bbox[1])
    xs_ = sorted(pc["xs"])
    xS = s((xs_[0] + xs_[-1]) / 2)
    fixed.append((xS, top_strap(t, pc, xS), CAP["CINT"][4]))
    rs = pc["rs"]
    yv = pc["ys"] + STRAP / 2
    t.box("metal4", rs[0], rs[3], rs[2], yv + 0.25)
    stack(t, (rs[0] + rs[2]) / 2, yv)
    fixed.append(((rs[0] + rs[2]) / 2, yv, "OUT"))
    assert {CAP[n][5] for n in OUT_CAPS} == {"OUT"}
    return (pc["left"], pc["bbot"], rs[2], pc["btop"])


def res_layout(cells, x0, yg):
    """VCM divider (upper chain, lower chain) and RREF from x0 right, guard strips'
    bottom at yg. Returns instances, met1 straps, stubs [(x, y, net)], extra via1s
    [(x, y, horiz)], met2 jogs, the arrays' extents and the right edge."""
    arrays = [DIV[0], DIV[1], RES[0]]
    cs = [cells[resname(w, l, len(n) - 1)] for _, w, l, n in arrays]
    inst, straps, node, ext = [], [], [], []
    x = x0
    for (name, w, l, nodes), c, gap in zip(arrays, cs, (RES_GAP, 5.5, RES_GAP)):
        ox, oy = x - c.bbox[0], yg - c.guard[1]
        inst.append((c.name, name, None, ox, oy))
        st, pos = div_chain(c, ox, oy, nodes)
        straps += st
        node.append({nodes[k]: xy for k, xy in pos.items()})
        ext.append(shift(c.bbox, ox, oy))
        x = ox + c.bbox[2] + gap
    gs = [shift(c.guard, i[3], i[4]) for c, i in zip(cs, inst)]
    for a, b in zip(gs, gs[1:]):            # guard strips (VGND) joined across the gaps
        straps.append((a[2] - 0.2, b[1], b[0] + 0.2, b[3]))
    nu, nl, nr = node
    stubs, vias, jogs = [], [], []
    # V6: the upper chain's end jogs over to the lower chain's end on met2
    (xa, ya), (xb, yb) = nu["V6"], nl["V6"]
    vias.append((xa, ya, False))
    jogs.append((min(xa, xb) - 0.15, ya - 0.15, max(xa, xb) + 0.15, ya + 0.15))
    for n, (xn, yn) in list(nu.items()) + list(nl.items()) + list(nr.items()):
        if n not in DIV_TAPS + ["VGND"] + list(RES_PORTS["RREF"].values()):
            continue
        if n == "V6" and (xn, yn) == (xa, ya):
            continue
        y0 = yn
        if n == "V6":
            y0 = min(ya, yb)
        if n == "VGND":     # the lower chain's end also ties to the guard strip below it
            y0 = (gs[1][1] + gs[1][3]) / 2
            vias.append((xn, y0, True))
        vias.append((xn, yn, False))
        if n in RES_PORTS["RREF"].values():
            # RREF's ends leave on met2 above it, sideways out from under CMB and CM
            # (which sit above RREF with their bottom plates on OUT)
            rr = ext[2]
            xt = rr[0] - 1.5 if xn < (rr[0] + rr[2]) / 2 else \
                rr[0] + mim(cells, "CMB").bbox[2] - mim(cells, "CMB").bbox[0] + 0.75
            yj = rr[3] + 0.3
            jogs.append((xn - 0.15, yn, xn + 0.15, yj + 0.15))
            jogs.append((min(xn, xt) - 0.15, yj - 0.15, max(xn, xt) + 0.15, yj + 0.15))
            xn, y0 = xt, yj
        stubs.append((xn, y0, n))
    return inst, straps, stubs, vias, jogs, ext, x - RES_GAP


def build_block(cells, pin_bx, n_m, n_d):
    """The block with n_m tracks in the main channel and n_d in the digital one.
    pin_bx: net -> x of its pin line (block coordinates). Returns the geometry,
    or "m" / "d" if that channel needs more tracks."""
    t = Tcl()
    inst = []           # (cellname, instname, orient, x, y)
    gc = lambda c: (c.guard[1] + c.guard[3]) / 2

    # ---------------- vertical plan, bottom to top
    rcs = [cells[resname(w, l, len(n) - 1)] for _, w, l, n in DIV + RES]
    yg = 0.3 + max(c.guard[1] - c.bbox[1] for c in rcs)
    res_top = yg + max(c.bbox[3] - c.guard[1] for c in rcs)
    ncs = [cells[devname("n", w, l)] for _, w, l, *_ in NMOS]
    y_nrail = res_top + 1.0 + max(gc(c) - c.bbox[1] for c in ncs)
    hh = max((c.guard[3] - c.guard[1]) / 2 for c in ncs)
    row_top = y_nrail + max(c.bbox[3] - gc(c) for c in ncs)
    ym0 = row_top + 2.0                     # main channel, first track
    mhi = ym0 + (n_m - 1) * TRACK_PITCH + 0.5
    pcs = [cells[devname("p", w, l)] for _, w, l, *_ in PMOS]
    y_prail = mhi + 1.5 + max(gc(c) - c.bbox[1] for c in pcs)
    hp = max((c.guard[3] - c.guard[1]) / 2 for c in pcs)
    y_s = s(y_prail + STD_LIFT)             # row A (flipped): VPWR rail
    yA = s(y_s + 2.72)                      # row A: VGND rail
    yd0 = yA + 0.24 + 1.5                   # digital channel, first track
    dhi = yd0 + (n_d - 1) * TRACK_PITCH + 0.5
    yB = s(dhi + 1.0 + 0.24)                # row B: VGND rail; VPWR at yB + 2.72
    core_top = yB + 2.72 + 0.3
    ci = mim(cells, "CINT")
    cint_top = 0.9 + ci.bbox[3] - ci.bbox[1]
    plate_top = max(core_top - 2.2, cint_top + STRAP_DY + STRAP + 1.4 + max(col_height(cells, c) for c in RIGHT_COLS),
                    max(col_height(cells, c) for c in LEFT_COLS) + 1.0)
    y_pin = max(core_top + 0.4, plate_top + 2.7)
    chy = {"m": ym0, "d": yd0}
    mid = {"m": (ym0 + mhi) / 2, "d": (yd0 + dhi) / 2}
    ntr = {"m": n_m, "d": n_d}

    # ---------------- which nets live in which channel
    rowof = {name: ("B" if i % 2 == 0 else "A") for i, (name, _, _) in enumerate(STD)}
    main_nets = {n for d in NMOS + PMOS for n in d[3:6]} | set(DIV_TAPS) | \
        set(RES_PORTS["RREF"].values()) | {n for c in CAP.values() for n in c[4:6]} | {"X", "VGND", "VDPWR"}
    dig_nets = {n for _, _, pins in STD for n in pins.values()} | set(PIN_OF) | {"VGND", "VDPWR"}
    feed = sorted(main_nets & dig_nets - {"VGND", "VDPWR"})  # met2 feedthroughs, digital to main
    # (the digital power tracks join the main ones on met4 at the block's left edge)
    PWX = {"VDPWR": -0.7, "VGND": -1.8}

    # ---------------- capacitors and pins: stubs that do not move
    core_x0 = 0.5
    rinst, rstraps, rstubs, rvias, rjogs, rext, res_right = res_layout(cells, core_x0, yg)
    inst += rinst
    for r in rstraps:
        t.box("metal1", *r)
    for x, y, h in rvias:
        t.via1(x, y, horiz=h)
    for r in rjogs:
        t.box("metal2", *r)
    fixed = []
    cint = out_caps(t, inst, cells, rext[2], fixed)
    lines = []          # (x of a column's met4 VGND line, its lowest y)

    def gap_xs(x):
        """x of every stub the left columns would put down, from gap start x."""
        out = []
        for col in LEFT_COLS:
            cs = [mim(cells, n) for n in col]
            out += [x + 0.2 + i * STACK_PITCH for i in range(len(col))]
            xr = x + 0.2 + (len(col) - 1) * STACK_PITCH + 0.2 + CLEAR + max(c.bbox[2] - c.bbox[0] for c in cs)
            if CAP[col[0]][5] != "VGND":
                out.append(xr - 0.24)
            out.append(xr - 0.25)       # the VGND line's stack onto the NMOS rail
            x = xr + CLEAR
        return out
    rx = [a[0] for a in rstubs] + [a[0] for a in fixed]
    x = 0.0
    while any(abs(g - r) < MIN_DX + 0.05 for g in gap_xs(x) for r in rx):
        x += 0.05
    for col in LEFT_COLS:
        xr, ylo = gnd_column(t, inst, cells, col, x, plate_top, fixed)
        lines.append((xr, ylo))
        x = xr + CLEAR
    if x - CLEAR > rext[2][0] - 1.25:
        sys.exit(f"left capacitor columns reach x {x - CLEAR:.2f}, over CMB / CM at {rext[2][0]:.2f}")
    for col in RIGHT_COLS:         # over CINT: their stacks too, above its top strap
        x = cint[0] + 0.2
        xr, ylo = gnd_column(t, inst, cells, col, x, plate_top, fixed)
        lines.append((xr, ylo))
    bank_right = max(xr for xr, _ in lines)
    for net, x in pin_bx.items():
        stack(t, x, y_pin)

    # provisional tracks: per channel, nets ordered by the share of their stubs
    # that come from above, spread evenly (finer than the real pitch)
    cnt = {"m": ({}, {}), "d": ({}, {})}

    def count(ch, up, n):
        d = cnt[ch][0 if up else 1]
        d[n] = d.get(n, 0) + 1
    for d in NMOS:
        for n in d[3:6]:
            count("m", False, n)
    for d in PMOS:
        for n in d[3:6]:
            count("m", True, n)
    for n in DIV_TAPS + ["VGND", "X", "VGND"] + list(RES_PORTS["RREF"].values()):
        count("m", False, n)
    count("m", True, "VDPWR")
    for x, y, n in fixed:
        count("m", y > mid["m"], n)
    for n in feed:
        count("m", True, n)
        count("d", False, n)
    for name, _, pins in STD:
        for n in pins.values():
            count("d", rowof[name] == "B", n)
    for n in PIN_OF:
        count("d", True, n)
    count("d", False, "VGND")
    count("d", True, "VGND")
    count("d", True, "VDPWR")
    order, ty = {}, {}
    for ch in ("m", "d"):
        top, bot = cnt[ch]
        nets = sorted((set(top) | set(bot)) - {"VGND", "VDPWR"},
                      key=lambda n: (top.get(n, 0) / (top.get(n, 0) + bot.get(n, 0)), n))
        order[ch] = ["VGND"] + nets + ["VDPWR"]
        p0 = (ntr[ch] - 1) * TRACK_PITCH / (len(order[ch]) - 1)
        ty[ch] = {n: chy[ch] + i * p0 for i, n in enumerate(order[ch])}

    # a stub: (x, y_from, net, group, channel it ends in, channel it starts in or
    # None). Feedthroughs start on the net's digital track.
    stubs = []
    obst = []       # (x1, y1, x2, y2, group): no other group's stub may cross

    def ends(a):
        return (ty[a[5]][a[2]] if a[5] else a[1]), ty[a[4]][a[2]]

    def ivl(a):
        y1, y2 = ends(a)
        return (min(y1, y2) - 0.25, max(y1, y2) + 0.25)

    def need(n1, g1, n2, g2):
        if (n1 in AGGRESSORS and n2 in VICTIMS) or (n2 in AGGRESSORS and n1 in VICTIMS):
            return SEP_DX
        if g1 == g2:
            return STD_DX if g1 == "std" else SAME_DX
        return MIN_DX

    def conflict(a, b):
        if a[2] == b[2] and abs(a[0] - b[0]) < 1e-6:
            return False
        if abs(a[0] - b[0]) >= need(a[2], a[3], b[2], b[3]) - 1e-6:
            return False
        ia, ib = ivl(a), ivl(b)
        return ia[0] < ib[1] and ib[0] < ia[1]

    def crosses(a):
        ia = ivl(a)
        return any(g != a[3] and a[0] + 0.3 > x1 and a[0] - 0.3 < x2 and ia[0] < y2 and y1 < ia[1]
                   for x1, y1, x2, y2, g in obst)

    def clear(cands):
        return all(not crosses(a) and not any(conflict(a, b) for b in stubs) for a in cands)

    for x, y, n in fixed:
        a = (x, y, n, "cap", "m", None)
        if not clear([a]):
            sys.exit(f"capacitor stubs collide: {a}")
        stubs.append(a)
    for net, x in pin_bx.items():
        a = (x, y_pin, net, "pin", "d", None)
        if not clear([a]):
            sys.exit(f"pin stub collides: {a}")
        stubs.append(a)

    # ---------------- resistor taps: stubs; the arrays: no other stub crosses them
    obst += [(e[0] - 0.3, e[1], e[2] + 0.3, e[3] + 0.3, "res") for e in rext + rjogs]
    cand = [(x, y, n, "res", "m", None) for x, y, n in rstubs]
    if not clear(cand):
        bad = [(a, [b for b in stubs if conflict(a, b)], crosses(a)) for a in cand if not clear([a])]
        sys.exit(f"resistor taps collide with the capacitor stubs: {bad}")
    stubs += cand
    # the columns' VGND lines down onto the NMOS rail
    for xr, ylo in lines:
        if ylo > y_nrail - 0.3:
            t.box("metal4", xr - 0.5, y_nrail - 0.3, xr, ylo)
        stack(t, xr - 0.25, y_nrail)
        t.via1(xr - 0.25, y_nrail, horiz=True)
        obst.append((xr - 0.6, y_nrail - 0.4, xr + 0.1, y_nrail + 0.4, "vgnd"))

    def left_stub(a, x0):
        """Shift a stub right from x0 until it clears; returns it placed."""
        x = x0
        while not clear([(x,) + a[1:]]):
            x += 0.05
        a = (s(x),) + a[1:]
        stubs.append(a)
        return a


    def first_fit(names, kind, y_rail, x0, gap):
        """Devices of one row, each at the leftmost x where it neither overlaps a
        device already placed nor puts a stub too close to another stub."""
        occ = []
        boxes = []
        for name in names:
            _, w, l, d, g_, s_ = dev[name]
            c = cells[devname(kind, w, l)]
            oy = y_rail - gc(c)
            gt = c.terms["G"]
            ysd = (lambda tm: tm[3] - 0.16) if kind == "n" else (lambda tm: tm[1] + 0.16)
            rel = [(sd_x(c.terms["D"], gt), ysd(c.terms["D"]), d),
                   (sd_x(c.terms["S"], gt), ysd(c.terms["S"]), s_),
                   ((gt[0] + gt[2]) / 2, (gt[1] + gt[3]) / 2, g_)]
            wdt = c.bbox[2] - c.bbox[0]
            x = x0
            while True:
                ov = [o for o in occ if x < o[1] + gap - 1e-9 and x + wdt + gap > o[0] + 1e-9]
                if ov:
                    x = s(max(o[1] for o in ov) + gap)
                    continue
                ox = x - c.bbox[0]
                if clear([(ox + rx, oy + ry, n, name, "m", None) for rx, ry, n in rel]):
                    break
                x = s(x + 0.05)
            occ.append((x, x + wdt))
            inst.append((c.name, name, None, ox, oy))
            boxes.append(shift(c.bbox, ox, oy))
            for lab, net in (("D", d), ("S", s_)):
                tm = shift(c.terms[lab], ox, oy)
                xx, yy, *_ = sd_access(t, tm, shift(gt, ox, oy), ysd(c.terms[lab]) + oy, net, name)
                stubs.append((xx, yy, net, name, "m", None))
            tm = shift(gt, ox, oy)
            xc, yc = (tm[0] + tm[2]) / 2, (tm[1] + tm[3]) / 2
            t.via1(xc, yc, horiz=True)
            stubs.append((xc, yc, g_, name, "m", None))
        return max(o[1] for o in occ), boxes

    # ---------------- NMOS row: rail at y_nrail, devices up from it
    dev = {d[0]: d for d in NMOS + PMOS}
    xr_n = left_stub((0, y_nrail, "VGND", "rail", "m", None), core_x0 + 0.4)[0]
    t.via1(xr_n, y_nrail)
    nmos_right, _ = first_fit(NMOS_ORDER, "n", y_nrail, xr_n + 0.6, GAP)
    t.box("metal1", xr_n - 0.3, y_nrail - hh, max([nmos_right] + [xr for xr, _ in lines]), y_nrail + hh)

    # ---------------- PMOS row: rail at y_prail, devices down from it
    xr_p = left_stub((0, y_prail, "VDPWR", "rail", "m", None), core_x0 + 0.4)[0]
    t.via1(xr_p, y_prail)
    pmos_right, nw = first_fit(PMOS_ORDER, "p", y_prail, xr_p + 0.6, GAP_P)
    t.box("metal1", xr_p - 0.3, y_prail - hp, pmos_right, y_prail + hp)
    t.box("nwell", min(b[0] for b in nw), min(b[1] for b in nw),
          max(b[2] for b in nw), max(b[3] for b in nw))

    # ---------------- std cells: row A over the PMOS (flipped, VPWR joined to the
    # PMOS rail), the digital channel, row B over it. Taps every TAP_EVERY um; a
    # fill cell wherever a cell's stubs would hit another stub.
    x_std = s(core_x0 + STD_X0)
    rows = {"A": dict(x=x_std, since=TAP_EVERY, ntap=0, sign=-1, orient="v", y0=yA,
                      rails=[("VGND", yA)]),
            "B": dict(x=x_std, since=TAP_EVERY, ntap=0, sign=1, orient=None, y0=yB,
                      rails=[("VGND", yB), ("VDPWR", s(yB + 2.72))])}
    cn = {"tap": 0, "fill": 0}
    acc = {}

    def put(r, cell, name):
        inst.append((f"sky130_fd_sc_hd__{cell}", name, r["orient"], r["x"], r["y0"]))

    def fill(r):
        put(r, "fill_1", f"xfill{cn['fill']}")
        cn["fill"] += 1
        r["x"] += 0.46
        r["since"] += 0.46

    def tap(r):
        rail = r["rails"][r["ntap"]] if r["ntap"] < len(r["rails"]) else None
        while rail and not clear([(r["x"] + 0.23, rail[1], rail[0], "std", "d", None)]):
            fill(r)
        put(r, "tapvpwrvgnd_1", f"xtap{cn['tap']}")
        if rail:            # the row's rails to their tracks
            x = r["x"] + 0.23
            t.via1(x, rail[1])
            stubs.append((x, rail[1], rail[0], "std", "d", None))
        cn["tap"] += 1
        r["ntap"] += 1
        r["x"] += 0.46
        r["since"] = 0.0

    for name, cell, pins in STD:
        if cell not in acc:
            acc[cell] = std_access(cell)
        width, pts = acc[cell]
        r = rows[rowof[name]]

        def cand():
            return [(r["x"] + pts[p][0], r["y0"] + r["sign"] * pts[p][1], n, "std", "d", None)
                    for p, n in pins.items()]
        while True:
            if r["since"] + width > TAP_EVERY or r["ntap"] < len(r["rails"]):
                tap(r)
            if clear(cand()):
                break
            fill(r)
        put(r, cell, name)
        for pin, net in pins.items():
            px, py, mc = pts[pin]
            x, y = r["x"] + px, r["y0"] + r["sign"] * py
            if mc:
                t.mcon(x, y)
            t.via1(x, y)
            stubs.append((x, y, net, "std", "d", None))
        r["x"] += width
        r["since"] += width
    for r in rows.values():
        tap(r)
    std_right = max(r["x"] for r in rows.values())
    # row A's VPWR rail onto the PMOS rail, and its n-well onto the PMOS n-well
    xb0, xb1 = x_std, min(pmos_right, rows["A"]["x"])
    if xb1 - xb0 < 5.0:
        sys.exit("std row A does not overlap the PMOS row")
    t.box("metal1", xb0, y_prail - hp, xb1, y_s + 0.24)
    t.box("nwell", xb0 - 0.6, y_prail, xb1, y_s + 1.0)

    # ---------------- feedthroughs: one met2 line per shared net, from its digital
    # track down to its main track: at the x of its transistors' mean, moved into
    # its span in the digital channel, then to the nearest free position
    for n in feed:
        xs = [a[0] for a in stubs if a[2] == n and a[3] in {d[0] for d in NMOS + PMOS}]
        xd = [a[0] for a in stubs if a[2] == n and a[4] == "d"]
        x0 = min(max(sum(xs) / len(xs), min(xd)), max(xd))
        for k in range(2000):
            x = s(x0 + (k // 2 + 1) * 0.05 * (1 if k % 2 else -1)) if k else s(x0)
            if x > core_x0 + 0.3 and clear([(x, None, n, "feed", "m", "d")]):
                break
        else:
            sys.exit(f"no feedthrough position for {n}")
        stubs.append((x, None, n, "feed", "m", "d"))

    # ---------------- the electrode leaves at the right end, below the block
    x_exit = s(max(nmos_right, bank_right, cint[2]) + 1.0)
    y_exit = -0.6
    a = (x_exit, y_exit, "X", "exit", "m", None)
    if not clear([a]):
        sys.exit("electrode exit collides")
    stubs.append(a)

    # ---------------- final tracks, per channel: nets in the provisional order,
    # each on the lowest track that keeps every pair of stubs sharing an x
    # position in the same vertical order and its span clear of the nets already
    # on that track
    span = {"m": {}, "d": {}}
    for a in stubs:
        for ch in (a[4], a[5]):
            if ch:
                lo, hi = span[ch].get(a[2], (a[0], a[0]))
                span[ch][a[2]] = (min(lo, a[0]), max(hi, a[0]))
    for n in ("VGND", "VDPWR"):                     # left edge: to each other, to the stripes
        for ch in ("m", "d"):
            span[ch][n] = (PWX[n], span[ch][n][1])
    below = {"m": {}, "d": {}}      # nets that must sit lower than a net
    xs = sorted(stubs, key=lambda a: a[0])
    for i, a in enumerate(xs):
        for b in xs[i + 1:]:
            if b[0] - a[0] >= SEP_DX:
                break
            if a[2] == b[2] or abs(a[0] - b[0]) >= need(a[2], a[3], b[2], b[3]) - 1e-6:
                continue
            ia, ib = ivl(a), ivl(b)
            lo, hi = (a, b) if ia[1] <= ib[0] else (b, a)
            # the lower stub's upper end and the upper stub's lower end
            (l1, l2), (h1, h2) = ends(lo), ends(hi)
            lu = (l1, lo[5]) if l1 > l2 else (l2, lo[4])
            hl = (h1, hi[5]) if h1 < h2 else (h2, hi[4])
            if lu[1] and lu[1] == hl[1]:
                below[lu[1]].setdefault(hi[2], set()).add(lo[2])

    def pair(n, m):
        return (n in AGGRESSORS and m in VICTIMS) or (m in AGGRESSORS and n in VICTIMS)

    track = {}
    for ch in ("m", "d"):
        sp = span[ch]
        tr = {"VGND": 0}
        used = {0: [(*sp["VGND"], "VGND")]}

        def fits(n, k):
            lo, hi = sp[n]
            for a, b, m in used.get(k, []):
                if lo - b < TRACK_SPACE and a - hi < TRACK_SPACE:
                    return False
            for m, km in tr.items():
                if pair(n, m) and abs(km - k) < SEP_TRACKS:
                    a, b = sp[m]
                    if lo - b < SEP_DX and a - hi < SEP_DX:
                        return False
            return True
        for n in order[ch][1:-1]:
            if n not in sp:
                continue
            k = max([tr[m] + 1 for m in below[ch].get(n, ()) if m in tr] + [1])
            while not fits(n, k):
                k += 1
            tr[n] = k
            used.setdefault(k, []).append((*sp[n], n))
        if max(tr.values()) + 1 > ntr[ch] - 1:
            return ch
        if any(m not in tr for n in tr for m in below[ch].get(n, ()) if m != "VDPWR"):
            sys.exit("track order")
        tr["VDPWR"] = ntr[ch] - 1
        track[ch] = tr
    ty = {ch: {n: chy[ch] + k * TRACK_PITCH for n, k in track[ch].items()} for ch in track}

    # ---------------- sanity: every pair of stubs again, with the final tracks
    for i, a in enumerate(xs):
        if crosses(a):
            sys.exit(f"stub crosses an obstacle: {a}")
        for b in xs[i + 1:]:
            if b[0] - a[0] >= SEP_DX:
                break
            if conflict(a, b):
                sys.exit(f"stub conflict: {a} vs {b}")

    # ---------------- stubs, tracks
    for a in stubs:
        y1, y2 = ends(a)
        if a[3] == "exit":
            continue        # the electrode leaves on met4, below
        t.box("metal2", a[0] - STUB_W / 2, min(y1, y2), a[0] + STUB_W / 2, max(y1, y2))
        t.via1(a[0], y2, horiz=True)
        if a[5]:
            t.via1(a[0], y1, horiz=True)
    for ch in ("m", "d"):
        for net, (lo, hi) in span[ch].items():
            y = ty[ch][net]
            t.box("metal1", lo - 0.3, y - TRACK_W / 2, hi + 0.3, y + TRACK_W / 2)
    # electrode: from its track straight down on a met4 strap to the block edge
    # (a 0.2 um met2 stub there was 270 squares, about 34 ohm in series with
    # the electrode); two cuts per via
    yx = ty["m"]["X"]
    for dx in (-EXIT_CUT, EXIT_CUT):
        t.via1(x_exit + dx, yx, horiz=True)
        t.via2(x_exit + dx, yx)
        t.via3(x_exit + dx, yx)
    t.box("metal3", x_exit - EXIT_CUT - 0.25, yx - 0.25, x_exit + EXIT_CUT + 0.25, yx + 0.25)
    t.box("metal4", x_exit - EXIT_W / 2, y_exit - 0.2, x_exit + EXIT_W / 2, yx + 0.2)
    for n, x in PWX.items():
        y1, y2 = ty["m"][n], ty["d"][n]
        t.box("metal4", x - 0.3, y1 - 0.3, x + 0.3, y2 + 0.3)
        for y in (y1, y2):
            t.via1(x, y, horiz=True)
            stack(t, x, y)
    yv = ty["m"]["VGND"]
    # ---------------- ports
    def port(net, layer, x, y, w, h):
        t.raw(f"box {s(x - w / 2)}um {s(y - h / 2)}um {s(x + w / 2)}um {s(y + h / 2)}um")
        t.raw(f"label {net} FreeSans 0.2u -{layer}")
        t.raw("port make")
        t.raw(f"port use {'ground' if net == 'VGND' else 'power' if net == 'VDPWR' else 'signal'}")
        t.raw(f"port class {'output' if net == 'BIT' else 'input' if net in PIN_OF else 'bidirectional'}")
    # every other net named on its track (readable extracted netlists)
    named = set(pin_bx) | {"X", "VGND", "VDPWR"}
    for ch in ("m", "d"):
        for net, (lo, hi) in sorted(span[ch].items()):
            if net not in named:
                named.add(net)
                t.raw(f"box {s(lo - 0.1)}um {s(ty[ch][net] - 0.1)}um {s(lo + 0.1)}um {s(ty[ch][net] + 0.1)}um")
                t.raw(f"label {net} FreeSans 0.1u -metal1")
    for net, x in pin_bx.items():
        port(net, "metal4", x, y_pin, 0.4, 0.4)
    port("X", "metal4", x_exit, y_exit, 0.4, 0.4)
    port("VGND", "metal1", span["m"]["VGND"][0] - 0.1, yv, 0.3, 0.3)
    port("VDPWR", "metal1", span["m"]["VDPWR"][0] - 0.1, ty["m"]["VDPWR"], 0.3, 0.3)

    tcl = [f"load {CORE} -silent", "snap internal"]
    for cell, name, orient, x, y in inst:
        o = f" {orient}" if orient else ""
        tcl.append(f"getcell {cell}{o} child 0 0 parent {s(x)}um {s(y)}um")
        tcl.append(f"identify {name}")
    tcl.append(t.flush())
    tcl += ["select clear", f"save {CORE}"]
    run_magic("\n".join(tcl), "core")
    right = max(x_exit + EXIT_W / 2, std_right, pmos_right, nmos_right)
    print(f"block: {right + 0.8:.1f} x {y_pin + 0.2 + 1.0:.1f} um; core from x {core_x0:.1f}: "
          f"NMOS to {nmos_right:.1f}, PMOS to {pmos_right:.1f}, std rows to {rows['A']['x']:.1f} / "
          f"{rows['B']['x']:.1f} ({cn['fill']} fills); bank to {bank_right:.1f}; "
          f"channels {n_m} / {n_d} tracks for {len(order['m'])} / {len(order['d'])} nets, "
          f"{len(feed)} feedthroughs; resistors to {res_right:.1f}")
    return {"y_pin": y_pin, "x_exit": x_exit, "y_exit": y_exit, "ty": ty, "pwx": PWX,
            "right": right, "bottom": -1.0, "top": y_pin + 0.2}


# ----------------------------------------------------------------------------
# Top cell
# ----------------------------------------------------------------------------
TILE_DEF = "tt_analog_1x2.def"
TIE_Y = 205.0       # tie-off row (VGND rail centre)
STRIPES = {"VDPWR": 1.0, "VGND": 4.0}
STRIPE_W = 2.0
BX = 36.0           # block origin x in the tile
BTOP = 203.5        # block top in the tile (under the tie-off row)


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
    pin_bx = {net: pin_x(pins, pin) - BX for net, pin in PIN_OF.items()}
    n_m, n_d = 14, 6
    while True:
        blk = build_block(cells, pin_bx, n_m, n_d)
        if blk == "m":
            n_m += 1
        elif blk == "d":
            n_d += 1
        else:
            break
        if n_m > 90 or n_d > 60:
            sys.exit("the channels do not close")
    by = s(BTOP - blk["top"])
    if BX + blk["right"] > 160.5 or by + blk["bottom"] < 3.0:
        sys.exit("block does not fit the tile")

    t = Tcl()
    tcl = [f"def read {TILE_DEF}", f"cellname rename tt_um_template {TOP}",
           f"load {TOP}", "snap internal"]
    for net, x in STRIPES.items():
        tcl += [f"box {x}um 5um {x + STRIPE_W}um 220.76um", "paint met4",
                f"label {net} FreeSans 0.25u -met4", "port make",
                f"port use {'ground' if net == 'VGND' else 'power'}",
                "port class bidirectional", "port connections n s e w"]
    sx = {n: x + STRIPE_W / 2 for n, x in STRIPES.items()}
    tcl.append(f"getcell {CORE} child 0 0 parent {BX}um {by}um")
    tcl.append("identify core")

    # power: 2 um straps from the stripes to the block's power lines on its left
    # edge (VGND on met4; VDPWR on met3, under the VGND stripe and line)
    ty, pwx = blk["ty"], blk["pwx"]
    yg_ = by + (ty["m"]["VGND"] + ty["m"]["VDPWR"]) / 2
    yp_ = by + (ty["d"]["VGND"] + ty["d"]["VDPWR"]) / 2
    t.box("metal4", STRIPES["VGND"], yg_ - 1.0, BX + pwx["VGND"] + 0.3, yg_ + 1.0)
    t.box("metal3", STRIPES["VDPWR"], yp_ - 1.0, BX + pwx["VDPWR"] + 0.3, yp_ + 1.0)
    for x in (sx["VDPWR"] - 0.5, sx["VDPWR"] + 0.5, BX + pwx["VDPWR"]):
        for dy in (-0.6, 0.0, 0.6):
            t.centred("via3", x, yp_ + dy, 0.32, 0.32, cut=True)
    # pins down to the block's stacks
    for net, pin in PIN_OF.items():
        x = pin_x(pins, pin)
        t.box("metal4", x - 0.2, by + blk["y_pin"] - 0.2, x + 0.2, TIE_Y - 1.0)
        t.box("metal4", x - 0.15, TIE_Y - 1.0, x + 0.15, pins[pin][3])
    # electrode down to ua[0]
    xe, ye = BX + blk["x_exit"], by + blk["y_exit"]
    xp = pin_x(pins, "ua[0]")
    t.box("metal4", xe - ELEC_W / 2, 1.6, xe + ELEC_W / 2, ye + 0.2)
    t.box("metal4", min(xp - 0.45, xe - ELEC_W / 2), 1.6, max(xp + 0.45, xe + ELEC_W / 2), 2.4)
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
    print(f"block in the tile: x {BX + blk['bottom'] * 0 - 0.8:.1f} .. {BX + blk['right']:.1f}, "
          f"y {by + blk['bottom']:.1f} .. {by + blk['top']:.1f} um")


def main():
    for f in os.listdir(HERE):
        if (f.startswith(P) and f.endswith(".mag")) or f == f"{TOP}.mag":
            os.remove(os.path.join(HERE, f))
    cells = gen_devices()
    build_top(cells)
    print(f"layout written: {CORE}.mag, {TOP}.mag")


if __name__ == "__main__":
    main()
