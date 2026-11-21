# SPDX-License-Identifier: Apache-2.0
# Creates the initial layout: an empty Tiny Tapeout analog tile with all pins
# placed and the power stripes drawn. Run it once via `make init`.
#
# Adapted from tt-support-tools tech/sky130A/def/analog/magic_init_project.tcl
# (Copyright (c) 2024-2025 Tiny Tapeout LTD, Uri Shaked). The tile DEFs in
# this directory come from the same place, tt-support-tools@0922544e.
#
# Environment:
#   TOP    top cell name (required)
#   VAPWR  1 to use the 3.3 V tile (tt_analog_1x2_3v3.def) with a VAPWR stripe

set TOP_LEVEL_CELL     $env(TOP)
set USE_VAPWR          [expr {[info exists env(VAPWR)] && $env(VAPWR) eq "1"}]
set TEMPLATE_FILE      [expr {$USE_VAPWR ? "tt_analog_1x2_3v3.def" : "tt_analog_1x2.def"}]
set POWER_STRIPE_WIDTH 2um                 ;# The minimum width is 1.2um

# Power stripes: NET name, x position. Add more stripes per net as needed.
set POWER_STRIPES {
    VDPWR 1um
    VGND  4um
}
if {$USE_VAPWR} {
    lappend POWER_STRIPES VAPWR 7um
}

if {[file exists ${TOP_LEVEL_CELL}.mag]} {
    puts stderr "${TOP_LEVEL_CELL}.mag already exists, refusing to overwrite it."
    quit -noprompt
}

# Read in the pin positions
def read $TEMPLATE_FILE
cellname rename tt_um_template $TOP_LEVEL_CELL

proc draw_power_stripe {name x} {
    global POWER_STRIPE_WIDTH
    box $x 5um $x 220.76um
    box width $POWER_STRIPE_WIDTH
    paint met4
    label $name FreeSans 0.25u -met4
    port make
    port use [expr {$name eq "VGND" ? "ground" : "power"}]
    port class bidirectional
    port connections n s e w
}

foreach {name x} $POWER_STRIPES {
    puts "Drawing power stripe $name at $x"
    draw_power_stripe $name $x
}

# Short met4 stub off ua[0] (touch electrode). The precheck requires every
# pin counted by `analog_pins` in info.yaml to touch metal, so the empty tile
# needs this to pass. Route your sense node to it.
goto ua\[0\]
box grow n 10um
paint met4

save ${TOP_LEVEL_CELL}.mag
quit -noprompt
