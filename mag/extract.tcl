# SPDX-License-Identifier: Apache-2.0
# Extracts the layout netlist. Run from the output directory (see Makefile).
# Environment:
#   TOP     top cell
#   MAGDIR  directory holding the .mag files
#   PEX     1 = parasitic R and C for simulation (see mag/pex_fix.py); else LVS netlist

set top $env(TOP)
addpath $env(MAGDIR)
load $top
select top cell
extract do local
if {[info exists env(PEX)] && $env(PEX) eq "1"} {
    # parasitic capacitance (including coupling) and wire resistance:
    # $top.c.spice   C only
    # $top.rc.spice  R and C (extresist splits every net into an RC network);
    #                mag/pex_fix.py merges the two into $top.pex.spice
    extract all
    ext2spice cthresh 0
    ext2spice -o $top.c.spice $top
    extract do resistance
    extract all
    ext2sim labels on
    ext2sim
    extresist threshold 0
    extresist mindelay 0
    extresist all
    ext2spice rthresh 0
    ext2spice extresist on
    ext2spice -o $top.rc.spice $top
} else {
    extract no capacitance
    extract no coupling
    extract no resistance
    extract all
    ext2spice lvs
    ext2spice -o $top.layout.spice $top
}
quit -noprompt
