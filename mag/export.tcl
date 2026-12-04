# SPDX-License-Identifier: Apache-2.0
# Exports GDS and LEF for the top cell into ../gds and ../lef.
# Run via `make gds`. Environment: TOP = top cell name.

set TOP $env(TOP)

load $TOP
select top cell

# GDS: full layout. Hierarchical interaction output is off: with it on, magic's
# NSDM closing (grow / shrink 0.185 um) bridged the n-diffusions of two
# offset std-cell rows across their shared VGND rail into a tap cell's PSDM,
# leaving a 0.165 um NSDM notch (KLayout MR_nsdm.SP.1 in the TT precheck).
# Off, the flattened layout differs only by that patch.
cif *hier write disable
gds write ../gds/${TOP}.gds

# LEF: abstract view with pins only, everything else hidden
lef write ../lef/${TOP}.lef -hide -pinonly

quit -noprompt
