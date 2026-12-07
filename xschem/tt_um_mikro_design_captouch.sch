v {xschem version=3.4.8RC file_version=1.2}
G {}
K {}
V {}
S {}
E {}
T {tt_um_mikro_design_captouch: Tiny Tapeout analog top level} 400 -560 0 0 0.7 0.7 {}
T {ua[0] = electrode, clk = modulator clock, ui_in[0] = EN, ui_in[5:1] = COMP[4:0], ui_in[7:6] = GAIN[1:0],
uio_in[1:0] = RANGE[1:0], uo_out[0] = BIT. Unused outputs are tied low with one conb_1 each (TT rule: no floating outputs).} 400 -500 0 0 0.4 0.4 {}
T {ena and rst_n are not used
(the modulator has its own EN, ui_in[0])} 400 320 0 0 0.35 0.35 {}
T {Tie-offs: one sky130_fd_sc_hd__conb_1 per unused output, LO driving the pin} 1240 -330 0 0 0.45 0.45 {}
C {devices/iopin.sym} 500 -320 0 1 {name=p1 lab=VDPWR}
C {devices/iopin.sym} 500 -260 0 1 {name=p2 lab=VGND}
C {devices/ipin.sym} 580 -200 0 0 {name=p3 lab=ui_in[7:0]}
C {devices/ipin.sym} 580 200 0 0 {name=p4 lab=uio_in[7:0]}
C {devices/ipin.sym} 580 260 0 0 {name=p5 lab=ena}
C {devices/ipin.sym} 580 -80 0 0 {name=p6 lab=clk}
C {devices/ipin.sym} 580 290 0 0 {name=p7 lab=rst_n}
C {devices/opin.sym} 1440 -240 0 0 {name=p8 lab=uo_out[7:0]}
C {devices/opin.sym} 1740 -240 0 0 {name=p9 lab=uio_out[7:0]}
C {devices/opin.sym} 2040 -240 0 0 {name=p10 lab=uio_oe[7:0]}
C {devices/iopin.sym} 1280 -240 0 0 {name=p11 lab=ua[7:0]}
C {captouch_sdm.sym} 1000 0 0 0 {name=x1}
C {sky130_stdcells/conb_1.sym} 1260 100 0 0 {name=xtie0 VGND=VGND VNB=VGND VPB=VDPWR VPWR=VDPWR prefix=sky130_fd_sc_hd__ }
C {sky130_stdcells/conb_1.sym} 1260 200 0 0 {name=xtie1 VGND=VGND VNB=VGND VPB=VDPWR VPWR=VDPWR prefix=sky130_fd_sc_hd__ }
C {sky130_stdcells/conb_1.sym} 1260 300 0 0 {name=xtie2 VGND=VGND VNB=VGND VPB=VDPWR VPWR=VDPWR prefix=sky130_fd_sc_hd__ }
C {sky130_stdcells/conb_1.sym} 1260 400 0 0 {name=xtie3 VGND=VGND VNB=VGND VPB=VDPWR VPWR=VDPWR prefix=sky130_fd_sc_hd__ }
C {sky130_stdcells/conb_1.sym} 1260 500 0 0 {name=xtie4 VGND=VGND VNB=VGND VPB=VDPWR VPWR=VDPWR prefix=sky130_fd_sc_hd__ }
C {sky130_stdcells/conb_1.sym} 1260 600 0 0 {name=xtie5 VGND=VGND VNB=VGND VPB=VDPWR VPWR=VDPWR prefix=sky130_fd_sc_hd__ }
C {sky130_stdcells/conb_1.sym} 1260 700 0 0 {name=xtie6 VGND=VGND VNB=VGND VPB=VDPWR VPWR=VDPWR prefix=sky130_fd_sc_hd__ }
C {sky130_stdcells/conb_1.sym} 1560 100 0 0 {name=xtie7 VGND=VGND VNB=VGND VPB=VDPWR VPWR=VDPWR prefix=sky130_fd_sc_hd__ }
C {sky130_stdcells/conb_1.sym} 1560 200 0 0 {name=xtie8 VGND=VGND VNB=VGND VPB=VDPWR VPWR=VDPWR prefix=sky130_fd_sc_hd__ }
C {sky130_stdcells/conb_1.sym} 1560 300 0 0 {name=xtie9 VGND=VGND VNB=VGND VPB=VDPWR VPWR=VDPWR prefix=sky130_fd_sc_hd__ }
C {sky130_stdcells/conb_1.sym} 1560 400 0 0 {name=xtie10 VGND=VGND VNB=VGND VPB=VDPWR VPWR=VDPWR prefix=sky130_fd_sc_hd__ }
C {sky130_stdcells/conb_1.sym} 1560 500 0 0 {name=xtie11 VGND=VGND VNB=VGND VPB=VDPWR VPWR=VDPWR prefix=sky130_fd_sc_hd__ }
C {sky130_stdcells/conb_1.sym} 1560 600 0 0 {name=xtie12 VGND=VGND VNB=VGND VPB=VDPWR VPWR=VDPWR prefix=sky130_fd_sc_hd__ }
C {sky130_stdcells/conb_1.sym} 1560 700 0 0 {name=xtie13 VGND=VGND VNB=VGND VPB=VDPWR VPWR=VDPWR prefix=sky130_fd_sc_hd__ }
C {sky130_stdcells/conb_1.sym} 1560 800 0 0 {name=xtie14 VGND=VGND VNB=VGND VPB=VDPWR VPWR=VDPWR prefix=sky130_fd_sc_hd__ }
C {sky130_stdcells/conb_1.sym} 1860 100 0 0 {name=xtie15 VGND=VGND VNB=VGND VPB=VDPWR VPWR=VDPWR prefix=sky130_fd_sc_hd__ }
C {sky130_stdcells/conb_1.sym} 1860 200 0 0 {name=xtie16 VGND=VGND VNB=VGND VPB=VDPWR VPWR=VDPWR prefix=sky130_fd_sc_hd__ }
C {sky130_stdcells/conb_1.sym} 1860 300 0 0 {name=xtie17 VGND=VGND VNB=VGND VPB=VDPWR VPWR=VDPWR prefix=sky130_fd_sc_hd__ }
C {sky130_stdcells/conb_1.sym} 1860 400 0 0 {name=xtie18 VGND=VGND VNB=VGND VPB=VDPWR VPWR=VDPWR prefix=sky130_fd_sc_hd__ }
C {sky130_stdcells/conb_1.sym} 1860 500 0 0 {name=xtie19 VGND=VGND VNB=VGND VPB=VDPWR VPWR=VDPWR prefix=sky130_fd_sc_hd__ }
C {sky130_stdcells/conb_1.sym} 1860 600 0 0 {name=xtie20 VGND=VGND VNB=VGND VPB=VDPWR VPWR=VDPWR prefix=sky130_fd_sc_hd__ }
C {sky130_stdcells/conb_1.sym} 1860 700 0 0 {name=xtie21 VGND=VGND VNB=VGND VPB=VDPWR VPWR=VDPWR prefix=sky130_fd_sc_hd__ }
C {sky130_stdcells/conb_1.sym} 1860 800 0 0 {name=xtie22 VGND=VGND VNB=VGND VPB=VDPWR VPWR=VDPWR prefix=sky130_fd_sc_hd__ }
N 880 -120 840 -120 {lab=VDPWR}
N 840 -120 840 -140 {lab=VDPWR}
N 880 120 840 120 {lab=VGND}
N 500 -320 560 -320 {lab=VDPWR}
N 500 -260 560 -260 {lab=VGND}
N 580 -200 760 -200 {lab=ui_in[7:0] bus=true}
N 760 -200 760 -90 {lab=ui_in[7:0] bus=true}
N 760 -90 760 -50 {lab=ui_in[7:0] bus=true}
N 760 -50 760 -30 {lab=ui_in[7:0] bus=true}
N 760 -30 760 -10 {lab=ui_in[7:0] bus=true}
N 760 -10 760 10 {lab=ui_in[7:0] bus=true}
N 760 10 760 30 {lab=ui_in[7:0] bus=true}
N 760 30 760 50 {lab=ui_in[7:0] bus=true}
N 760 50 760 70 {lab=ui_in[7:0] bus=true}
N 770 -100 880 -100 {lab=ui_in[0]}
N 770 -60 880 -60 {lab=ui_in[1]}
N 770 -40 880 -40 {lab=ui_in[2]}
N 770 -20 880 -20 {lab=ui_in[3]}
N 770 0 880 0 {lab=ui_in[4]}
N 770 20 880 20 {lab=ui_in[5]}
N 770 40 880 40 {lab=ui_in[6]}
N 770 60 880 60 {lab=ui_in[7]}
N 580 -80 880 -80 {lab=clk}
N 580 200 740 200 {lab=uio_in[7:0] bus=true}
N 740 200 740 110 {lab=uio_in[7:0] bus=true}
N 740 110 740 90 {lab=uio_in[7:0] bus=true}
N 750 80 880 80 {lab=uio_in[0]}
N 750 100 880 100 {lab=uio_in[1]}
N 1240 -10 1240 -240 {lab=ua[7:0] bus=true}
N 1240 -240 1280 -240 {lab=ua[7:0] bus=true}
N 1120 -20 1230 -20 {lab=ua[0]}
N 1320 120 1390 120 {lab=uo_out[7]}
N 1320 220 1390 220 {lab=uo_out[6]}
N 1320 320 1390 320 {lab=uo_out[5]}
N 1320 420 1390 420 {lab=uo_out[4]}
N 1320 520 1390 520 {lab=uo_out[3]}
N 1320 620 1390 620 {lab=uo_out[2]}
N 1320 720 1390 720 {lab=uo_out[1]}
N 1120 20 1390 20 {lab=uo_out[0]}
N 1440 -240 1400 -240 {lab=uo_out[7:0] bus=true}
N 1400 -240 1400 30 {lab=uo_out[7:0] bus=true}
N 1400 30 1400 130 {lab=uo_out[7:0] bus=true}
N 1400 130 1400 230 {lab=uo_out[7:0] bus=true}
N 1400 230 1400 330 {lab=uo_out[7:0] bus=true}
N 1400 330 1400 430 {lab=uo_out[7:0] bus=true}
N 1400 430 1400 530 {lab=uo_out[7:0] bus=true}
N 1400 530 1400 630 {lab=uo_out[7:0] bus=true}
N 1400 630 1400 730 {lab=uo_out[7:0] bus=true}
N 1620 120 1690 120 {lab=uio_out[7]}
N 1620 220 1690 220 {lab=uio_out[6]}
N 1620 320 1690 320 {lab=uio_out[5]}
N 1620 420 1690 420 {lab=uio_out[4]}
N 1620 520 1690 520 {lab=uio_out[3]}
N 1620 620 1690 620 {lab=uio_out[2]}
N 1620 720 1690 720 {lab=uio_out[1]}
N 1620 820 1690 820 {lab=uio_out[0]}
N 1740 -240 1700 -240 {lab=uio_out[7:0] bus=true}
N 1700 -240 1700 130 {lab=uio_out[7:0] bus=true}
N 1700 130 1700 230 {lab=uio_out[7:0] bus=true}
N 1700 230 1700 330 {lab=uio_out[7:0] bus=true}
N 1700 330 1700 430 {lab=uio_out[7:0] bus=true}
N 1700 430 1700 530 {lab=uio_out[7:0] bus=true}
N 1700 530 1700 630 {lab=uio_out[7:0] bus=true}
N 1700 630 1700 730 {lab=uio_out[7:0] bus=true}
N 1700 730 1700 830 {lab=uio_out[7:0] bus=true}
N 1920 120 1990 120 {lab=uio_oe[7]}
N 1920 220 1990 220 {lab=uio_oe[6]}
N 1920 320 1990 320 {lab=uio_oe[5]}
N 1920 420 1990 420 {lab=uio_oe[4]}
N 1920 520 1990 520 {lab=uio_oe[3]}
N 1920 620 1990 620 {lab=uio_oe[2]}
N 1920 720 1990 720 {lab=uio_oe[1]}
N 1920 820 1990 820 {lab=uio_oe[0]}
N 2040 -240 2000 -240 {lab=uio_oe[7:0] bus=true}
N 2000 -240 2000 130 {lab=uio_oe[7:0] bus=true}
N 2000 130 2000 230 {lab=uio_oe[7:0] bus=true}
N 2000 230 2000 330 {lab=uio_oe[7:0] bus=true}
N 2000 330 2000 430 {lab=uio_oe[7:0] bus=true}
N 2000 430 2000 530 {lab=uio_oe[7:0] bus=true}
N 2000 530 2000 630 {lab=uio_oe[7:0] bus=true}
N 2000 630 2000 730 {lab=uio_oe[7:0] bus=true}
N 2000 730 2000 830 {lab=uio_oe[7:0] bus=true}
C {devices/vdd.sym} 840 -140 0 0 {name=l1 global=false lab=VDPWR}
C {devices/gnd.sym} 840 120 0 0 {name=l2 global=false lab=VGND}
C {devices/vdd.sym} 560 -320 0 0 {name=l3 global=false lab=VDPWR}
C {devices/gnd.sym} 560 -260 0 0 {name=l4 global=false lab=VGND}
C {devices/bus_tap.sym} 760 -90 0 0 {name=l5 format="" hide_texts=true lab=[0]}
C {devices/lab_wire.sym} 870 -100 0 0 {name=l6 sig_type=std_logic lab=ui_in[0]}
C {devices/bus_tap.sym} 760 -50 0 0 {name=l7 format="" hide_texts=true lab=[1]}
C {devices/lab_wire.sym} 870 -60 0 0 {name=l8 sig_type=std_logic lab=ui_in[1]}
C {devices/bus_tap.sym} 760 -30 0 0 {name=l9 format="" hide_texts=true lab=[2]}
C {devices/lab_wire.sym} 870 -40 0 0 {name=l10 sig_type=std_logic lab=ui_in[2]}
C {devices/bus_tap.sym} 760 -10 0 0 {name=l11 format="" hide_texts=true lab=[3]}
C {devices/lab_wire.sym} 870 -20 0 0 {name=l12 sig_type=std_logic lab=ui_in[3]}
C {devices/bus_tap.sym} 760 10 0 0 {name=l13 format="" hide_texts=true lab=[4]}
C {devices/lab_wire.sym} 870 0 0 0 {name=l14 sig_type=std_logic lab=ui_in[4]}
C {devices/bus_tap.sym} 760 30 0 0 {name=l15 format="" hide_texts=true lab=[5]}
C {devices/lab_wire.sym} 870 20 0 0 {name=l16 sig_type=std_logic lab=ui_in[5]}
C {devices/bus_tap.sym} 760 50 0 0 {name=l17 format="" hide_texts=true lab=[6]}
C {devices/lab_wire.sym} 870 40 0 0 {name=l18 sig_type=std_logic lab=ui_in[6]}
C {devices/bus_tap.sym} 760 70 0 0 {name=l19 format="" hide_texts=true lab=[7]}
C {devices/lab_wire.sym} 870 60 0 0 {name=l20 sig_type=std_logic lab=ui_in[7]}
C {devices/bus_tap.sym} 740 90 0 0 {name=l21 format="" hide_texts=true lab=[0]}
C {devices/lab_wire.sym} 870 80 0 0 {name=l22 sig_type=std_logic lab=uio_in[0]}
C {devices/bus_tap.sym} 740 110 0 0 {name=l23 format="" hide_texts=true lab=[1]}
C {devices/lab_wire.sym} 870 100 0 0 {name=l24 sig_type=std_logic lab=uio_in[1]}
C {devices/bus_tap.sym} 1240 -10 0 1 {name=l25 format="" hide_texts=true lab=[0]}
C {devices/lab_wire.sym} 1220 -20 0 0 {name=l26 sig_type=std_logic lab=ua[0]}
C {devices/bus_tap.sym} 1400 130 0 1 {name=l27 format="" hide_texts=true lab=[7]}
C {devices/lab_wire.sym} 1388 120 0 0 {name=l28 sig_type=std_logic lab=uo_out[7]}
C {devices/bus_tap.sym} 1400 230 0 1 {name=l29 format="" hide_texts=true lab=[6]}
C {devices/lab_wire.sym} 1388 220 0 0 {name=l30 sig_type=std_logic lab=uo_out[6]}
C {devices/bus_tap.sym} 1400 330 0 1 {name=l31 format="" hide_texts=true lab=[5]}
C {devices/lab_wire.sym} 1388 320 0 0 {name=l32 sig_type=std_logic lab=uo_out[5]}
C {devices/bus_tap.sym} 1400 430 0 1 {name=l33 format="" hide_texts=true lab=[4]}
C {devices/lab_wire.sym} 1388 420 0 0 {name=l34 sig_type=std_logic lab=uo_out[4]}
C {devices/bus_tap.sym} 1400 530 0 1 {name=l35 format="" hide_texts=true lab=[3]}
C {devices/lab_wire.sym} 1388 520 0 0 {name=l36 sig_type=std_logic lab=uo_out[3]}
C {devices/bus_tap.sym} 1400 630 0 1 {name=l37 format="" hide_texts=true lab=[2]}
C {devices/lab_wire.sym} 1388 620 0 0 {name=l38 sig_type=std_logic lab=uo_out[2]}
C {devices/bus_tap.sym} 1400 730 0 1 {name=l39 format="" hide_texts=true lab=[1]}
C {devices/lab_wire.sym} 1388 720 0 0 {name=l40 sig_type=std_logic lab=uo_out[1]}
C {devices/bus_tap.sym} 1400 30 0 1 {name=l41 format="" hide_texts=true lab=[0]}
C {devices/lab_wire.sym} 1388 20 0 0 {name=l42 sig_type=std_logic lab=uo_out[0]}
C {devices/bus_tap.sym} 1700 130 0 1 {name=l43 format="" hide_texts=true lab=[7]}
C {devices/lab_wire.sym} 1688 120 0 0 {name=l44 sig_type=std_logic lab=uio_out[7]}
C {devices/bus_tap.sym} 1700 230 0 1 {name=l45 format="" hide_texts=true lab=[6]}
C {devices/lab_wire.sym} 1688 220 0 0 {name=l46 sig_type=std_logic lab=uio_out[6]}
C {devices/bus_tap.sym} 1700 330 0 1 {name=l47 format="" hide_texts=true lab=[5]}
C {devices/lab_wire.sym} 1688 320 0 0 {name=l48 sig_type=std_logic lab=uio_out[5]}
C {devices/bus_tap.sym} 1700 430 0 1 {name=l49 format="" hide_texts=true lab=[4]}
C {devices/lab_wire.sym} 1688 420 0 0 {name=l50 sig_type=std_logic lab=uio_out[4]}
C {devices/bus_tap.sym} 1700 530 0 1 {name=l51 format="" hide_texts=true lab=[3]}
C {devices/lab_wire.sym} 1688 520 0 0 {name=l52 sig_type=std_logic lab=uio_out[3]}
C {devices/bus_tap.sym} 1700 630 0 1 {name=l53 format="" hide_texts=true lab=[2]}
C {devices/lab_wire.sym} 1688 620 0 0 {name=l54 sig_type=std_logic lab=uio_out[2]}
C {devices/bus_tap.sym} 1700 730 0 1 {name=l55 format="" hide_texts=true lab=[1]}
C {devices/lab_wire.sym} 1688 720 0 0 {name=l56 sig_type=std_logic lab=uio_out[1]}
C {devices/bus_tap.sym} 1700 830 0 1 {name=l57 format="" hide_texts=true lab=[0]}
C {devices/lab_wire.sym} 1688 820 0 0 {name=l58 sig_type=std_logic lab=uio_out[0]}
C {devices/bus_tap.sym} 2000 130 0 1 {name=l59 format="" hide_texts=true lab=[7]}
C {devices/lab_wire.sym} 1988 120 0 0 {name=l60 sig_type=std_logic lab=uio_oe[7]}
C {devices/bus_tap.sym} 2000 230 0 1 {name=l61 format="" hide_texts=true lab=[6]}
C {devices/lab_wire.sym} 1988 220 0 0 {name=l62 sig_type=std_logic lab=uio_oe[6]}
C {devices/bus_tap.sym} 2000 330 0 1 {name=l63 format="" hide_texts=true lab=[5]}
C {devices/lab_wire.sym} 1988 320 0 0 {name=l64 sig_type=std_logic lab=uio_oe[5]}
C {devices/bus_tap.sym} 2000 430 0 1 {name=l65 format="" hide_texts=true lab=[4]}
C {devices/lab_wire.sym} 1988 420 0 0 {name=l66 sig_type=std_logic lab=uio_oe[4]}
C {devices/bus_tap.sym} 2000 530 0 1 {name=l67 format="" hide_texts=true lab=[3]}
C {devices/lab_wire.sym} 1988 520 0 0 {name=l68 sig_type=std_logic lab=uio_oe[3]}
C {devices/bus_tap.sym} 2000 630 0 1 {name=l69 format="" hide_texts=true lab=[2]}
C {devices/lab_wire.sym} 1988 620 0 0 {name=l70 sig_type=std_logic lab=uio_oe[2]}
C {devices/bus_tap.sym} 2000 730 0 1 {name=l71 format="" hide_texts=true lab=[1]}
C {devices/lab_wire.sym} 1988 720 0 0 {name=l72 sig_type=std_logic lab=uio_oe[1]}
C {devices/bus_tap.sym} 2000 830 0 1 {name=l73 format="" hide_texts=true lab=[0]}
C {devices/lab_wire.sym} 1988 820 0 0 {name=l74 sig_type=std_logic lab=uio_oe[0]}
C {devices/title.sym} 400 1000 0 0 {name=l0 author="Mikro Design"}
