/*
 * Copyright (c) 2026 Mikro Design
 * SPDX-License-Identifier: Apache-2.0
 *
 * Blackbox stub for the analog macro. The real design lives in xschem/
 * (schematic) and mag/ (layout); this file only declares the ports so the
 * Tiny Tapeout flow can instantiate the hard macro.
 *
 * If the design uses the 3.3 V supply, uncomment VAPWR, set
 * `uses_vapwr: true` in info.yaml and initialise the layout with VAPWR=1
 * (see README).
 */

`default_nettype none

module tt_um_mikro_design_captouch (
    input  wire       VGND,
    input  wire       VDPWR,    // 1.8v power supply
//    input  wire       VAPWR,    // 3.3v power supply
    input  wire [7:0] ui_in,    // Dedicated inputs
    output wire [7:0] uo_out,   // Dedicated outputs
    input  wire [7:0] uio_in,   // IOs: Input path
    output wire [7:0] uio_out,  // IOs: Output path
    output wire [7:0] uio_oe,   // IOs: Enable path (active high: 0=input, 1=output)
    inout  wire [7:0] ua,       // Analog pins, only ua[5:0] can be used
    input  wire       ena,      // always 1 when the design is powered, so you can ignore it
    input  wire       clk,      // clock
    input  wire       rst_n     // reset_n - low to reset
);

endmodule
