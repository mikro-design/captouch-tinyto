# SPDX-License-Identifier: Apache-2.0
# Runs a full magic DRC on the top cell and prints the violations.
# Run via `make drc`. Environment: TOP = top cell name.
#
# This is a quick local check. The Tiny Tapeout precheck (run in CI) also does
# KLayout DRC and pin/boundary checks, so a clean magic DRC is necessary but
# not sufficient.

set TOP $env(TOP)

load $TOP
select top cell
drc style drc(full)
drc check
drc catchup

set count [drc list count total]
puts "DRC: $count violation(s) in $TOP"
if {$count > 0} {
    foreach {rule boxes} [drc listall why] {
        puts "  [llength $boxes] x $rule"
    }
    exit 1
}
quit -noprompt
