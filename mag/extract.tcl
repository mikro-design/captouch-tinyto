# SPDX-License-Identifier: Apache-2.0
# Extracts the layout netlist. Run from the output directory (see Makefile).
# Environment:
#   TOP     top cell
#   MAGDIR  directory holding the .mag files
#   PEX     1 = parasitic R and C for simulation (see mag/pex_fix.py); else LVS netlist

set top $env(TOP)
addpath $env(MAGDIR)
load $top
if {[info exists env(PEX)] && $env(PEX) eq "1"} {
    # Parasitics from a flat copy: the capacitor plates sit over the PMOS and
    # std-cell n-wells, and magic's hierarchical resistance extraction does not
    # handle MIM cells overlapping well cells (bogus pwell/nwell overlap errors,
    # then extresist crashes). The flat copy has the same devices and nets.
    flatten ${top}_flat
    load ${top}_flat
}
select top cell
extract do local
if {[info exists env(PEX)] && $env(PEX) eq "1"} {
    # parasitic capacitance (including coupling) and wire resistance:
    # $top.c.spice   C only
    # $top.rc.spice  R and C (extresist splits every net into an RC network);
    #                mag/pex_fix.py merges the two into $top.pex.spice
    extract all
    ext2spice cthresh 0
    ext2spice -o $top.c.spice ${top}_flat
    extract do resistance
    extract all
    ext2sim labels on
    ext2sim
    extresist threshold 0
    extresist mindelay 0
    extresist all
    ext2spice rthresh 0
    ext2spice extresist on
    ext2spice -o $top.rc.spice ${top}_flat
    # the flat copy's netlists under the top cell's name
    foreach f [list $top.c.spice $top.rc.spice] {
        set fh [open $f r]; set txt [read $fh]; close $fh
        regsub -all "${top}_flat" $txt $top txt
        set fh [open $f w]; puts -nonewline $fh $txt; close $fh
    }
} else {
    extract no capacitance
    extract no coupling
    extract no resistance
    extract all
    ext2spice lvs
    ext2spice -o $top.layout.spice $top
}
quit -noprompt
