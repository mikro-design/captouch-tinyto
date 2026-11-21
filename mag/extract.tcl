# SPDX-License-Identifier: Apache-2.0
# Extracts the layout netlist. Run from the output directory (see Makefile).
# Environment:
#   TOP     top cell
#   MAGDIR  directory holding the .mag files
#   PEX     1 = keep parasitic capacitance (for simulation); else LVS netlist

set top $env(TOP)
addpath $env(MAGDIR)
load $top
select top cell
extract do local
if {[info exists env(PEX)] && $env(PEX) eq "1"} {
    extract all
    ext2spice cthresh 0
    ext2spice -o $top.pex.spice $top
} else {
    extract no capacitance
    extract no coupling
    extract no resistance
    extract all
    ext2spice lvs
    ext2spice -o $top.layout.spice $top
}
quit -noprompt
