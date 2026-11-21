# SPDX-License-Identifier: Apache-2.0
# Exports GDS and LEF for the top cell into ../gds and ../lef.
# Run via `make gds`. Environment: TOP = top cell name.

set TOP $env(TOP)

load $TOP
select top cell

# GDS: full layout
gds write ../gds/${TOP}.gds

# LEF: abstract view with pins only, everything else hidden
lef write ../lef/${TOP}.lef -hide -pinonly

quit -noprompt
