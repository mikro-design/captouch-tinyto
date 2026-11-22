v {xschem version=3.4.8RC file_version=1.2}
G {}
K {}
V {}
S {}
E {}
T {tt_um_mikro_design_captouch: Tiny Tapeout analog top level} -40 -1060 0 0 0.6 0.6 {}
T {ua[0] = electrode, clk = modulator clock, ui_in[0] = EN, ui_in[5:1] = COMP[4:0], ui_in[7:6] = GAIN[1:0],
uio_in[1:0] = RANGE[1:0], uo_out[0] = BIT. Unused outputs are tied low with one conb_1 each (TT rule: no floating outputs).} -40 -1010 0 0 0.35 0.35 {}
C {devices/iopin.sym} 20 -900 0 0 {name=p1 lab=VDPWR}
C {devices/iopin.sym} 20 -870 0 0 {name=p2 lab=VGND}
C {devices/ipin.sym} 20 -840 0 0 {name=p3 lab=ui_in[7:0]}
C {devices/ipin.sym} 20 -810 0 0 {name=p4 lab=uio_in[7:0]}
C {devices/ipin.sym} 20 -780 0 0 {name=p5 lab=ena}
C {devices/ipin.sym} 20 -750 0 0 {name=p6 lab=clk}
C {devices/ipin.sym} 20 -720 0 0 {name=p7 lab=rst_n}
C {devices/opin.sym} 20 -690 0 0 {name=p8 lab=uo_out[7:0]}
C {devices/opin.sym} 20 -660 0 0 {name=p9 lab=uio_out[7:0]}
C {devices/opin.sym} 20 -630 0 0 {name=p10 lab=uio_oe[7:0]}
C {devices/iopin.sym} 20 -600 0 0 {name=p11 lab=ua[7:0]}
C {captouch_sdm.sym} 500 -650 0 0 {name=x1}
N 380 -770.0 340 -770.0 {lab=VDPWR}
C {devices/lab_pin.sym} 340 -770.0 0 0 {name=l12 sig_type=std_logic lab=VDPWR}
N 380 -750.0 340 -750.0 {lab=ui_in[0]}
C {devices/lab_pin.sym} 340 -750.0 0 0 {name=l13 sig_type=std_logic lab=ui_in[0]}
N 380 -730.0 340 -730.0 {lab=clk}
C {devices/lab_pin.sym} 340 -730.0 0 0 {name=l14 sig_type=std_logic lab=clk}
N 380 -710.0 340 -710.0 {lab=ui_in[1]}
C {devices/lab_pin.sym} 340 -710.0 0 0 {name=l15 sig_type=std_logic lab=ui_in[1]}
N 380 -690.0 340 -690.0 {lab=ui_in[2]}
C {devices/lab_pin.sym} 340 -690.0 0 0 {name=l16 sig_type=std_logic lab=ui_in[2]}
N 380 -670.0 340 -670.0 {lab=ui_in[3]}
C {devices/lab_pin.sym} 340 -670.0 0 0 {name=l17 sig_type=std_logic lab=ui_in[3]}
N 380 -650.0 340 -650.0 {lab=ui_in[4]}
C {devices/lab_pin.sym} 340 -650.0 0 0 {name=l18 sig_type=std_logic lab=ui_in[4]}
N 380 -630.0 340 -630.0 {lab=ui_in[5]}
C {devices/lab_pin.sym} 340 -630.0 0 0 {name=l19 sig_type=std_logic lab=ui_in[5]}
N 380 -610.0 340 -610.0 {lab=ui_in[6]}
C {devices/lab_pin.sym} 340 -610.0 0 0 {name=l20 sig_type=std_logic lab=ui_in[6]}
N 380 -590.0 340 -590.0 {lab=ui_in[7]}
C {devices/lab_pin.sym} 340 -590.0 0 0 {name=l21 sig_type=std_logic lab=ui_in[7]}
N 380 -570.0 340 -570.0 {lab=uio_in[0]}
C {devices/lab_pin.sym} 340 -570.0 0 0 {name=l22 sig_type=std_logic lab=uio_in[0]}
N 380 -550.0 340 -550.0 {lab=uio_in[1]}
C {devices/lab_pin.sym} 340 -550.0 0 0 {name=l23 sig_type=std_logic lab=uio_in[1]}
N 380 -530.0 340 -530.0 {lab=VGND}
C {devices/lab_pin.sym} 340 -530.0 0 0 {name=l24 sig_type=std_logic lab=VGND}
N 620 -670 660 -670 {lab=ua[0]}
C {devices/lab_pin.sym} 660 -670 0 1 {name=l25 sig_type=std_logic lab=ua[0]}
N 620 -630 660 -630 {lab=uo_out[0]}
C {devices/lab_pin.sym} 660 -630 0 1 {name=l26 sig_type=std_logic lab=uo_out[0]}
C {sky130_stdcells/conb_1.sym} 900 -880 0 0 {name=xtie0 VGND=VGND VNB=VGND VPB=VDPWR VPWR=VDPWR prefix=sky130_fd_sc_hd__ }
N 960 -860 980 -860 {lab=uo_out[7]}
C {devices/lab_pin.sym} 980 -860 0 1 {name=l27 sig_type=std_logic lab=uo_out[7]}
C {sky130_stdcells/conb_1.sym} 1160 -880 0 0 {name=xtie1 VGND=VGND VNB=VGND VPB=VDPWR VPWR=VDPWR prefix=sky130_fd_sc_hd__ }
N 1220 -860 1240 -860 {lab=uo_out[6]}
C {devices/lab_pin.sym} 1240 -860 0 1 {name=l28 sig_type=std_logic lab=uo_out[6]}
C {sky130_stdcells/conb_1.sym} 1420 -880 0 0 {name=xtie2 VGND=VGND VNB=VGND VPB=VDPWR VPWR=VDPWR prefix=sky130_fd_sc_hd__ }
N 1480 -860 1500 -860 {lab=uo_out[5]}
C {devices/lab_pin.sym} 1500 -860 0 1 {name=l29 sig_type=std_logic lab=uo_out[5]}
C {sky130_stdcells/conb_1.sym} 1680 -880 0 0 {name=xtie3 VGND=VGND VNB=VGND VPB=VDPWR VPWR=VDPWR prefix=sky130_fd_sc_hd__ }
N 1740 -860 1760 -860 {lab=uo_out[4]}
C {devices/lab_pin.sym} 1760 -860 0 1 {name=l30 sig_type=std_logic lab=uo_out[4]}
C {sky130_stdcells/conb_1.sym} 1940 -880 0 0 {name=xtie4 VGND=VGND VNB=VGND VPB=VDPWR VPWR=VDPWR prefix=sky130_fd_sc_hd__ }
N 2000 -860 2020 -860 {lab=uo_out[3]}
C {devices/lab_pin.sym} 2020 -860 0 1 {name=l31 sig_type=std_logic lab=uo_out[3]}
C {sky130_stdcells/conb_1.sym} 2200 -880 0 0 {name=xtie5 VGND=VGND VNB=VGND VPB=VDPWR VPWR=VDPWR prefix=sky130_fd_sc_hd__ }
N 2260 -860 2280 -860 {lab=uo_out[2]}
C {devices/lab_pin.sym} 2280 -860 0 1 {name=l32 sig_type=std_logic lab=uo_out[2]}
C {sky130_stdcells/conb_1.sym} 900 -770 0 0 {name=xtie6 VGND=VGND VNB=VGND VPB=VDPWR VPWR=VDPWR prefix=sky130_fd_sc_hd__ }
N 960 -750 980 -750 {lab=uo_out[1]}
C {devices/lab_pin.sym} 980 -750 0 1 {name=l33 sig_type=std_logic lab=uo_out[1]}
C {sky130_stdcells/conb_1.sym} 1160 -770 0 0 {name=xtie7 VGND=VGND VNB=VGND VPB=VDPWR VPWR=VDPWR prefix=sky130_fd_sc_hd__ }
N 1220 -750 1240 -750 {lab=uio_out[7]}
C {devices/lab_pin.sym} 1240 -750 0 1 {name=l34 sig_type=std_logic lab=uio_out[7]}
C {sky130_stdcells/conb_1.sym} 1420 -770 0 0 {name=xtie8 VGND=VGND VNB=VGND VPB=VDPWR VPWR=VDPWR prefix=sky130_fd_sc_hd__ }
N 1480 -750 1500 -750 {lab=uio_out[6]}
C {devices/lab_pin.sym} 1500 -750 0 1 {name=l35 sig_type=std_logic lab=uio_out[6]}
C {sky130_stdcells/conb_1.sym} 1680 -770 0 0 {name=xtie9 VGND=VGND VNB=VGND VPB=VDPWR VPWR=VDPWR prefix=sky130_fd_sc_hd__ }
N 1740 -750 1760 -750 {lab=uio_out[5]}
C {devices/lab_pin.sym} 1760 -750 0 1 {name=l36 sig_type=std_logic lab=uio_out[5]}
C {sky130_stdcells/conb_1.sym} 1940 -770 0 0 {name=xtie10 VGND=VGND VNB=VGND VPB=VDPWR VPWR=VDPWR prefix=sky130_fd_sc_hd__ }
N 2000 -750 2020 -750 {lab=uio_out[4]}
C {devices/lab_pin.sym} 2020 -750 0 1 {name=l37 sig_type=std_logic lab=uio_out[4]}
C {sky130_stdcells/conb_1.sym} 2200 -770 0 0 {name=xtie11 VGND=VGND VNB=VGND VPB=VDPWR VPWR=VDPWR prefix=sky130_fd_sc_hd__ }
N 2260 -750 2280 -750 {lab=uio_out[3]}
C {devices/lab_pin.sym} 2280 -750 0 1 {name=l38 sig_type=std_logic lab=uio_out[3]}
C {sky130_stdcells/conb_1.sym} 900 -660 0 0 {name=xtie12 VGND=VGND VNB=VGND VPB=VDPWR VPWR=VDPWR prefix=sky130_fd_sc_hd__ }
N 960 -640 980 -640 {lab=uio_out[2]}
C {devices/lab_pin.sym} 980 -640 0 1 {name=l39 sig_type=std_logic lab=uio_out[2]}
C {sky130_stdcells/conb_1.sym} 1160 -660 0 0 {name=xtie13 VGND=VGND VNB=VGND VPB=VDPWR VPWR=VDPWR prefix=sky130_fd_sc_hd__ }
N 1220 -640 1240 -640 {lab=uio_out[1]}
C {devices/lab_pin.sym} 1240 -640 0 1 {name=l40 sig_type=std_logic lab=uio_out[1]}
C {sky130_stdcells/conb_1.sym} 1420 -660 0 0 {name=xtie14 VGND=VGND VNB=VGND VPB=VDPWR VPWR=VDPWR prefix=sky130_fd_sc_hd__ }
N 1480 -640 1500 -640 {lab=uio_out[0]}
C {devices/lab_pin.sym} 1500 -640 0 1 {name=l41 sig_type=std_logic lab=uio_out[0]}
C {sky130_stdcells/conb_1.sym} 1680 -660 0 0 {name=xtie15 VGND=VGND VNB=VGND VPB=VDPWR VPWR=VDPWR prefix=sky130_fd_sc_hd__ }
N 1740 -640 1760 -640 {lab=uio_oe[7]}
C {devices/lab_pin.sym} 1760 -640 0 1 {name=l42 sig_type=std_logic lab=uio_oe[7]}
C {sky130_stdcells/conb_1.sym} 1940 -660 0 0 {name=xtie16 VGND=VGND VNB=VGND VPB=VDPWR VPWR=VDPWR prefix=sky130_fd_sc_hd__ }
N 2000 -640 2020 -640 {lab=uio_oe[6]}
C {devices/lab_pin.sym} 2020 -640 0 1 {name=l43 sig_type=std_logic lab=uio_oe[6]}
C {sky130_stdcells/conb_1.sym} 2200 -660 0 0 {name=xtie17 VGND=VGND VNB=VGND VPB=VDPWR VPWR=VDPWR prefix=sky130_fd_sc_hd__ }
N 2260 -640 2280 -640 {lab=uio_oe[5]}
C {devices/lab_pin.sym} 2280 -640 0 1 {name=l44 sig_type=std_logic lab=uio_oe[5]}
C {sky130_stdcells/conb_1.sym} 900 -550 0 0 {name=xtie18 VGND=VGND VNB=VGND VPB=VDPWR VPWR=VDPWR prefix=sky130_fd_sc_hd__ }
N 960 -530 980 -530 {lab=uio_oe[4]}
C {devices/lab_pin.sym} 980 -530 0 1 {name=l45 sig_type=std_logic lab=uio_oe[4]}
C {sky130_stdcells/conb_1.sym} 1160 -550 0 0 {name=xtie19 VGND=VGND VNB=VGND VPB=VDPWR VPWR=VDPWR prefix=sky130_fd_sc_hd__ }
N 1220 -530 1240 -530 {lab=uio_oe[3]}
C {devices/lab_pin.sym} 1240 -530 0 1 {name=l46 sig_type=std_logic lab=uio_oe[3]}
C {sky130_stdcells/conb_1.sym} 1420 -550 0 0 {name=xtie20 VGND=VGND VNB=VGND VPB=VDPWR VPWR=VDPWR prefix=sky130_fd_sc_hd__ }
N 1480 -530 1500 -530 {lab=uio_oe[2]}
C {devices/lab_pin.sym} 1500 -530 0 1 {name=l47 sig_type=std_logic lab=uio_oe[2]}
C {sky130_stdcells/conb_1.sym} 1680 -550 0 0 {name=xtie21 VGND=VGND VNB=VGND VPB=VDPWR VPWR=VDPWR prefix=sky130_fd_sc_hd__ }
N 1740 -530 1760 -530 {lab=uio_oe[1]}
C {devices/lab_pin.sym} 1760 -530 0 1 {name=l48 sig_type=std_logic lab=uio_oe[1]}
C {sky130_stdcells/conb_1.sym} 1940 -550 0 0 {name=xtie22 VGND=VGND VNB=VGND VPB=VDPWR VPWR=VDPWR prefix=sky130_fd_sc_hd__ }
N 2000 -530 2020 -530 {lab=uio_oe[0]}
C {devices/lab_pin.sym} 2020 -530 0 1 {name=l49 sig_type=std_logic lab=uio_oe[0]}
C {devices/title.sym} 160 -100 0 0 {name=l0 author="Mikro Design"}
