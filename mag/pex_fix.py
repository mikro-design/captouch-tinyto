#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
"""Merge magic's R+C extraction with the device data of its C-only extraction.

  pex_fix.py RC_NETLIST C_NETLIST > PEX_NETLIST

magic's extresist splits every net into an RC network, but it writes the MOS
devices with ad = as = pd = ps = 0 (the junction area stays on the original
node, which the device no longer touches) and it adds the source/drain
diffusion resistance that the PDK model already includes through its default
nrd/nrs. This script
  - matches every device of the R+C netlist, with its wire resistors shorted,
    to a C-only device of the same type and size on the same nets (exit 1 if
    any device is left over on either side),
  - copies ad/as/pd/ps from that device (swapping them if drain and source
    are listed the other way round),
  - sets nrd = 0 / nrs = 0 where magic extracted the diffusion resistance
    (the terminal is an extresist subnode, name ending in .tN), so it is
    counted once.
"""
import re
import sys


def logical_lines(fn):
    out = []
    for line in open(fn):
        line = line.rstrip("\n")
        if line.startswith("+") and out:
            out[-1] += " " + line[1:]
        else:
            out.append(line)
    return out


def device(tokens):
    pos = [a for a in tokens[1:] if "=" not in a]
    par = {a.split("=")[0].lower(): a.split("=")[1] for a in tokens[1:] if "=" in a}
    return pos[:-1], pos[-1], par


def key(model, par, terms):
    """Device identity independent of numbering and drain/source order."""
    size = tuple(par.get(k) for k in ("w", "l", "m", "mult", "mf"))
    if "fet" in model:
        return model, size, terms[1], terms[3], frozenset((terms[0], terms[2]))
    return model, size, tuple(terms)


def main():
    rc, c = sys.argv[1], sys.argv[2]
    rc_lines = logical_lines(rc)
    cdev, cnets = {}, set()
    for line in logical_lines(c):
        t = line.split()
        if t and t[0][0] in "Xx":
            terms, model, par = device(t)
            cdev.setdefault(key(model, par, terms), []).append((terms, par))
            cnets.update(terms)

    parent = {}

    def find(a):
        parent.setdefault(a, a)
        while parent[a] != a:
            parent[a] = parent[parent[a]]
            a = parent[a]
        return a

    for line in rc_lines:
        t = line.split()
        if t and t[0][0] in "Rr" and len(t) >= 4 and "=" not in t[3]:
            parent[find(t[1])] = find(t[2])
    groups = {}
    for line in rc_lines:
        t = line.split()
        if t and t[0][0] in "Xx":
            for n in device(t)[0]:
                groups.setdefault(find(n), set()).add(n)
    for n in list(parent):
        groups.setdefault(find(n), set()).add(n)
    net = {}
    for g, names in groups.items():
        base = {re.sub(r"\.(n|t)\d+$", "", n) for n in names}
        cand = (base | {b + "#" for b in base}) & cnets
        if len(cand) != 1:
            sys.exit(f"pex_fix: R+C net {sorted(names)[:3]} matches C-only nets {sorted(cand)[:3]}")
        net[g] = cand.pop()

    out, errors, swapped, fixed = [], 0, 0, 0
    for line in rc_lines:
        t = line.split()
        if not t or t[0][0] not in "Xx" or "fet" not in line:
            out.append(line)
            continue
        terms, model, par = device(t)
        mine = [net[find(n)] for n in terms]
        match = cdev.get(key(model, par, mine))
        if not match:
            errors += 1
            print(f"pex_fix: no C-only device for {t[0]} {model} {mine}", file=sys.stderr)
            continue
        cterms, cpar = match.pop(0)
        if [mine[0], mine[2]] == [cterms[0], cterms[2]]:
            area = {k: cpar.get(k, "0") for k in ("ad", "as", "pd", "ps")}
        elif [mine[0], mine[2]] == [cterms[2], cterms[0]]:
            area = {"ad": cpar.get("as", "0"), "as": cpar.get("ad", "0"),
                    "pd": cpar.get("ps", "0"), "ps": cpar.get("pd", "0")}
            swapped += 1
        else:
            errors += 1
            print(f"pex_fix: {t[0]} drain/source {mine} vs {cterms}", file=sys.stderr)
            continue
        par.update(area)
        sub = lambda n: re.search(r"\.t\d+$", n) is not None
        if sub(terms[0]):
            par["nrd"] = "0"
        if sub(terms[2]):
            par["nrs"] = "0"
        fixed += 1
        out.append(" ".join([t[0]] + terms + [model] + [f"{k}={v}" for k, v in par.items()]))
    left = sum(len(v) for k, v in cdev.items() if "fet" in k[0])
    if errors or left:
        sys.exit(f"pex_fix: {errors} R+C devices without a C-only match, {left} C-only MOS left over")
    print(f"* pex_fix.py: {fixed} MOS devices: junction areas from the C-only extraction "
          f"({swapped} with drain/source swapped), nrd/nrs = 0 where magic extracted the "
          f"diffusion resistance")
    print("\n".join(out))


if __name__ == "__main__":
    main()
