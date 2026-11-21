v {xschem version=3.4.8RC file_version=1.2}
G {}
K {}
V {}
S {}
E {}
T {captouch_core: self-capacitance relaxation oscillator} -40 -1060 0 0 0.6 0.6 {}
T {A switched current source/sink ramps the electrode X between the Schmitt
trigger thresholds (~0.47 V / ~1.2 V). f = I / (2 C dV); C = electrode + pad.
I ~ 1 uA (RANGE=0) or ~3.2 uA (RANGE=1). EN=0 stops the oscillator and grounds X.} -40 -1010 0 0 0.35 0.35 {}
C {devices/iopin.sym} 20 -880 0 0 {name=p1 lab=VDPWR}
C {devices/iopin.sym} 20 -850 0 0 {name=p2 lab=VGND}
C {devices/ipin.sym} 20 -820 0 0 {name=p3 lab=EN}
C {devices/ipin.sym} 20 -790 0 0 {name=p4 lab=RANGE}
C {devices/iopin.sym} 20 -760 0 0 {name=p5 lab=X}
C {devices/opin.sym} 20 -730 0 0 {name=p6 lab=OSC}
T {Bias: I = (VDPWR - VGS) / R} 260 -900 0 0 0.4 0.4 {}
C {sky130_fd_pr/pfet_01v8.sym} 340 -800 0 0 {name=MPEN
W=2
L=1
nf=1
mult=1
ad="expr('int((@nf + 1)/2) * @W / @nf * 0.29')"
pd="expr('2*int((@nf + 1)/2) * (@W / @nf + 0.29)')"
as="expr('int((@nf + 2)/2) * @W / @nf * 0.29')"
ps="expr('2*int((@nf + 2)/2) * (@W / @nf + 0.29)')"
nrd="expr('0.29 / @W ')" nrs="expr('0.29 / @W ')"
sa=0 sb=0 sd=0
model=pfet_01v8
spiceprefix=X}
N 360 -770 360 -750 {lab=RT}
C {devices/lab_pin.sym} 360 -750 0 1 {name=l7 sig_type=std_logic lab=RT}
N 360 -830 360 -850 {lab=VDPWR}
C {devices/lab_pin.sym} 360 -850 0 1 {name=l8 sig_type=std_logic lab=VDPWR}
N 320 -800 300 -800 {lab=EN_N}
C {devices/lab_pin.sym} 300 -800 0 0 {name=l9 sig_type=std_logic lab=EN_N}
N 360 -800 380 -800 {lab=VDPWR}
C {devices/lab_pin.sym} 380 -800 0 1 {name=l10 sig_type=std_logic lab=VDPWR}
C {sky130_fd_pr/pfet_01v8.sym} 560 -800 0 0 {name=MPRG
W=2
L=1
nf=1
mult=1
ad="expr('int((@nf + 1)/2) * @W / @nf * 0.29')"
pd="expr('2*int((@nf + 1)/2) * (@W / @nf + 0.29)')"
as="expr('int((@nf + 2)/2) * @W / @nf * 0.29')"
ps="expr('2*int((@nf + 2)/2) * (@W / @nf + 0.29)')"
nrd="expr('0.29 / @W ')" nrs="expr('0.29 / @W ')"
sa=0 sb=0 sd=0
model=pfet_01v8
spiceprefix=X}
N 580 -770 580 -750 {lab=RM}
C {devices/lab_pin.sym} 580 -750 0 1 {name=l11 sig_type=std_logic lab=RM}
N 580 -830 580 -850 {lab=RT}
C {devices/lab_pin.sym} 580 -850 0 1 {name=l12 sig_type=std_logic lab=RT}
N 540 -800 520 -800 {lab=RANGE_N}
C {devices/lab_pin.sym} 520 -800 0 0 {name=l13 sig_type=std_logic lab=RANGE_N}
N 580 -800 600 -800 {lab=VDPWR}
C {devices/lab_pin.sym} 600 -800 0 1 {name=l14 sig_type=std_logic lab=VDPWR}
C {sky130_fd_pr/res_xhigh_po_0p35.sym} 300 -620 0 0 {name=RB1
L=20
model=res_xhigh_po_0p35
spiceprefix=X
mult=1}
N 300 -650 300 -670 {lab=RT}
C {devices/lab_pin.sym} 300 -670 0 1 {name=l15 sig_type=std_logic lab=RT}
N 300 -590 300 -570 {lab=RB1}
C {devices/lab_pin.sym} 300 -570 0 1 {name=l16 sig_type=std_logic lab=RB1}
N 280 -620 260 -620 {lab=VGND}
C {devices/lab_pin.sym} 260 -620 0 0 {name=l17 sig_type=std_logic lab=VGND}
C {sky130_fd_pr/res_xhigh_po_0p35.sym} 420 -620 0 0 {name=RB2
L=20
model=res_xhigh_po_0p35
spiceprefix=X
mult=1}
N 420 -650 420 -670 {lab=RB1}
C {devices/lab_pin.sym} 420 -670 0 1 {name=l18 sig_type=std_logic lab=RB1}
N 420 -590 420 -570 {lab=RB2}
C {devices/lab_pin.sym} 420 -570 0 1 {name=l19 sig_type=std_logic lab=RB2}
N 400 -620 380 -620 {lab=VGND}
C {devices/lab_pin.sym} 380 -620 0 0 {name=l20 sig_type=std_logic lab=VGND}
C {sky130_fd_pr/res_xhigh_po_0p35.sym} 540 -620 0 0 {name=RB3
L=20
model=res_xhigh_po_0p35
spiceprefix=X
mult=1}
N 540 -650 540 -670 {lab=RB2}
C {devices/lab_pin.sym} 540 -670 0 1 {name=l21 sig_type=std_logic lab=RB2}
N 540 -590 540 -570 {lab=RB3}
C {devices/lab_pin.sym} 540 -570 0 1 {name=l22 sig_type=std_logic lab=RB3}
N 520 -620 500 -620 {lab=VGND}
C {devices/lab_pin.sym} 500 -620 0 0 {name=l23 sig_type=std_logic lab=VGND}
C {sky130_fd_pr/res_xhigh_po_0p35.sym} 660 -620 0 0 {name=RB4
L=20
model=res_xhigh_po_0p35
spiceprefix=X
mult=1}
N 660 -650 660 -670 {lab=RB3}
C {devices/lab_pin.sym} 660 -670 0 1 {name=l24 sig_type=std_logic lab=RB3}
N 660 -590 660 -570 {lab=RB4}
C {devices/lab_pin.sym} 660 -570 0 1 {name=l25 sig_type=std_logic lab=RB4}
N 640 -620 620 -620 {lab=VGND}
C {devices/lab_pin.sym} 620 -620 0 0 {name=l26 sig_type=std_logic lab=VGND}
C {sky130_fd_pr/res_xhigh_po_0p35.sym} 780 -620 0 0 {name=RB5
L=20
model=res_xhigh_po_0p35
spiceprefix=X
mult=1}
N 780 -650 780 -670 {lab=RB4}
C {devices/lab_pin.sym} 780 -670 0 1 {name=l27 sig_type=std_logic lab=RB4}
N 780 -590 780 -570 {lab=RB5}
C {devices/lab_pin.sym} 780 -570 0 1 {name=l28 sig_type=std_logic lab=RB5}
N 760 -620 740 -620 {lab=VGND}
C {devices/lab_pin.sym} 740 -620 0 0 {name=l29 sig_type=std_logic lab=VGND}
C {sky130_fd_pr/res_xhigh_po_0p35.sym} 900 -620 0 0 {name=RB6
L=20
model=res_xhigh_po_0p35
spiceprefix=X
mult=1}
N 900 -650 900 -670 {lab=RB5}
C {devices/lab_pin.sym} 900 -670 0 1 {name=l30 sig_type=std_logic lab=RB5}
N 900 -590 900 -570 {lab=RM}
C {devices/lab_pin.sym} 900 -570 0 1 {name=l31 sig_type=std_logic lab=RM}
N 880 -620 860 -620 {lab=VGND}
C {devices/lab_pin.sym} 860 -620 0 0 {name=l32 sig_type=std_logic lab=VGND}
C {sky130_fd_pr/res_xhigh_po_0p35.sym} 1020 -620 0 0 {name=RA1
L=10
model=res_xhigh_po_0p35
spiceprefix=X
mult=1}
N 1020 -650 1020 -670 {lab=RM}
C {devices/lab_pin.sym} 1020 -670 0 1 {name=l33 sig_type=std_logic lab=RM}
N 1020 -590 1020 -570 {lab=RA1}
C {devices/lab_pin.sym} 1020 -570 0 1 {name=l34 sig_type=std_logic lab=RA1}
N 1000 -620 980 -620 {lab=VGND}
C {devices/lab_pin.sym} 980 -620 0 0 {name=l35 sig_type=std_logic lab=VGND}
C {sky130_fd_pr/res_xhigh_po_0p35.sym} 1140 -620 0 0 {name=RA2
L=10
model=res_xhigh_po_0p35
spiceprefix=X
mult=1}
N 1140 -650 1140 -670 {lab=RA1}
C {devices/lab_pin.sym} 1140 -670 0 1 {name=l36 sig_type=std_logic lab=RA1}
N 1140 -590 1140 -570 {lab=RA2}
C {devices/lab_pin.sym} 1140 -570 0 1 {name=l37 sig_type=std_logic lab=RA2}
N 1120 -620 1100 -620 {lab=VGND}
C {devices/lab_pin.sym} 1100 -620 0 0 {name=l38 sig_type=std_logic lab=VGND}
C {sky130_fd_pr/res_xhigh_po_0p35.sym} 1260 -620 0 0 {name=RA3
L=10
model=res_xhigh_po_0p35
spiceprefix=X
mult=1}
N 1260 -650 1260 -670 {lab=RA2}
C {devices/lab_pin.sym} 1260 -670 0 1 {name=l39 sig_type=std_logic lab=RA2}
N 1260 -590 1260 -570 {lab=RA3}
C {devices/lab_pin.sym} 1260 -570 0 1 {name=l40 sig_type=std_logic lab=RA3}
N 1240 -620 1220 -620 {lab=VGND}
C {devices/lab_pin.sym} 1220 -620 0 0 {name=l41 sig_type=std_logic lab=VGND}
C {sky130_fd_pr/res_xhigh_po_0p35.sym} 1380 -620 0 0 {name=RA4
L=10
model=res_xhigh_po_0p35
spiceprefix=X
mult=1}
N 1380 -650 1380 -670 {lab=RA3}
C {devices/lab_pin.sym} 1380 -670 0 1 {name=l42 sig_type=std_logic lab=RA3}
N 1380 -590 1380 -570 {lab=NB}
C {devices/lab_pin.sym} 1380 -570 0 1 {name=l43 sig_type=std_logic lab=NB}
N 1360 -620 1340 -620 {lab=VGND}
C {devices/lab_pin.sym} 1340 -620 0 0 {name=l44 sig_type=std_logic lab=VGND}
C {sky130_fd_pr/nfet_01v8.sym} 340 -440 0 0 {name=MN0
W=2
L=4
nf=1
mult=1
ad="expr('int((@nf + 1)/2) * @W / @nf * 0.29')"
pd="expr('2*int((@nf + 1)/2) * (@W / @nf + 0.29)')"
as="expr('int((@nf + 2)/2) * @W / @nf * 0.29')"
ps="expr('2*int((@nf + 2)/2) * (@W / @nf + 0.29)')"
nrd="expr('0.29 / @W ')" nrs="expr('0.29 / @W ')"
sa=0 sb=0 sd=0
model=nfet_01v8
spiceprefix=X}
N 360 -470 360 -490 {lab=NB}
C {devices/lab_pin.sym} 360 -490 0 1 {name=l45 sig_type=std_logic lab=NB}
N 360 -410 360 -390 {lab=VGND}
C {devices/lab_pin.sym} 360 -390 0 1 {name=l46 sig_type=std_logic lab=VGND}
N 320 -440 300 -440 {lab=NB}
C {devices/lab_pin.sym} 300 -440 0 0 {name=l47 sig_type=std_logic lab=NB}
N 360 -440 380 -440 {lab=VGND}
C {devices/lab_pin.sym} 380 -440 0 1 {name=l48 sig_type=std_logic lab=VGND}
C {sky130_fd_pr/nfet_01v8.sym} 560 -440 0 0 {name=MNOFF
W=0.5
L=1
nf=1
mult=1
ad="expr('int((@nf + 1)/2) * @W / @nf * 0.29')"
pd="expr('2*int((@nf + 1)/2) * (@W / @nf + 0.29)')"
as="expr('int((@nf + 2)/2) * @W / @nf * 0.29')"
ps="expr('2*int((@nf + 2)/2) * (@W / @nf + 0.29)')"
nrd="expr('0.29 / @W ')" nrs="expr('0.29 / @W ')"
sa=0 sb=0 sd=0
model=nfet_01v8
spiceprefix=X}
N 580 -470 580 -490 {lab=NB}
C {devices/lab_pin.sym} 580 -490 0 1 {name=l49 sig_type=std_logic lab=NB}
N 580 -410 580 -390 {lab=VGND}
C {devices/lab_pin.sym} 580 -390 0 1 {name=l50 sig_type=std_logic lab=VGND}
N 540 -440 520 -440 {lab=EN_N}
C {devices/lab_pin.sym} 520 -440 0 0 {name=l51 sig_type=std_logic lab=EN_N}
N 580 -440 600 -440 {lab=VGND}
C {devices/lab_pin.sym} 600 -440 0 1 {name=l52 sig_type=std_logic lab=VGND}
T {Mirrors, charge/discharge switches} 1560 -900 0 0 0.4 0.4 {}
C {sky130_fd_pr/nfet_01v8.sym} 1640 -440 0 0 {name=MN1
W=2
L=4
nf=1
mult=1
ad="expr('int((@nf + 1)/2) * @W / @nf * 0.29')"
pd="expr('2*int((@nf + 1)/2) * (@W / @nf + 0.29)')"
as="expr('int((@nf + 2)/2) * @W / @nf * 0.29')"
ps="expr('2*int((@nf + 2)/2) * (@W / @nf + 0.29)')"
nrd="expr('0.29 / @W ')" nrs="expr('0.29 / @W ')"
sa=0 sb=0 sd=0
model=nfet_01v8
spiceprefix=X}
N 1660 -470 1660 -490 {lab=PB}
C {devices/lab_pin.sym} 1660 -490 0 1 {name=l53 sig_type=std_logic lab=PB}
N 1660 -410 1660 -390 {lab=VGND}
C {devices/lab_pin.sym} 1660 -390 0 1 {name=l54 sig_type=std_logic lab=VGND}
N 1620 -440 1600 -440 {lab=NB}
C {devices/lab_pin.sym} 1600 -440 0 0 {name=l55 sig_type=std_logic lab=NB}
N 1660 -440 1680 -440 {lab=VGND}
C {devices/lab_pin.sym} 1680 -440 0 1 {name=l56 sig_type=std_logic lab=VGND}
C {sky130_fd_pr/pfet_01v8.sym} 1640 -800 0 0 {name=MP0
W=4
L=2
nf=1
mult=1
ad="expr('int((@nf + 1)/2) * @W / @nf * 0.29')"
pd="expr('2*int((@nf + 1)/2) * (@W / @nf + 0.29)')"
as="expr('int((@nf + 2)/2) * @W / @nf * 0.29')"
ps="expr('2*int((@nf + 2)/2) * (@W / @nf + 0.29)')"
nrd="expr('0.29 / @W ')" nrs="expr('0.29 / @W ')"
sa=0 sb=0 sd=0
model=pfet_01v8
spiceprefix=X}
N 1660 -770 1660 -750 {lab=PB}
C {devices/lab_pin.sym} 1660 -750 0 1 {name=l57 sig_type=std_logic lab=PB}
N 1660 -830 1660 -850 {lab=VDPWR}
C {devices/lab_pin.sym} 1660 -850 0 1 {name=l58 sig_type=std_logic lab=VDPWR}
N 1620 -800 1600 -800 {lab=PB}
C {devices/lab_pin.sym} 1600 -800 0 0 {name=l59 sig_type=std_logic lab=PB}
N 1660 -800 1680 -800 {lab=VDPWR}
C {devices/lab_pin.sym} 1680 -800 0 1 {name=l60 sig_type=std_logic lab=VDPWR}
C {sky130_fd_pr/pfet_01v8.sym} 1860 -800 0 0 {name=MPOFF
W=0.5
L=1
nf=1
mult=1
ad="expr('int((@nf + 1)/2) * @W / @nf * 0.29')"
pd="expr('2*int((@nf + 1)/2) * (@W / @nf + 0.29)')"
as="expr('int((@nf + 2)/2) * @W / @nf * 0.29')"
ps="expr('2*int((@nf + 2)/2) * (@W / @nf + 0.29)')"
nrd="expr('0.29 / @W ')" nrs="expr('0.29 / @W ')"
sa=0 sb=0 sd=0
model=pfet_01v8
spiceprefix=X}
N 1880 -770 1880 -750 {lab=PB}
C {devices/lab_pin.sym} 1880 -750 0 1 {name=l61 sig_type=std_logic lab=PB}
N 1880 -830 1880 -850 {lab=VDPWR}
C {devices/lab_pin.sym} 1880 -850 0 1 {name=l62 sig_type=std_logic lab=VDPWR}
N 1840 -800 1820 -800 {lab=EN}
C {devices/lab_pin.sym} 1820 -800 0 0 {name=l63 sig_type=std_logic lab=EN}
N 1880 -800 1900 -800 {lab=VDPWR}
C {devices/lab_pin.sym} 1900 -800 0 1 {name=l64 sig_type=std_logic lab=VDPWR}
C {sky130_fd_pr/pfet_01v8.sym} 2080 -800 0 0 {name=MP1
W=4
L=2
nf=1
mult=1
ad="expr('int((@nf + 1)/2) * @W / @nf * 0.29')"
pd="expr('2*int((@nf + 1)/2) * (@W / @nf + 0.29)')"
as="expr('int((@nf + 2)/2) * @W / @nf * 0.29')"
ps="expr('2*int((@nf + 2)/2) * (@W / @nf + 0.29)')"
nrd="expr('0.29 / @W ')" nrs="expr('0.29 / @W ')"
sa=0 sb=0 sd=0
model=pfet_01v8
spiceprefix=X}
N 2100 -770 2100 -750 {lab=PS}
C {devices/lab_pin.sym} 2100 -750 0 1 {name=l65 sig_type=std_logic lab=PS}
N 2100 -830 2100 -850 {lab=VDPWR}
C {devices/lab_pin.sym} 2100 -850 0 1 {name=l66 sig_type=std_logic lab=VDPWR}
N 2060 -800 2040 -800 {lab=PB}
C {devices/lab_pin.sym} 2040 -800 0 0 {name=l67 sig_type=std_logic lab=PB}
N 2100 -800 2120 -800 {lab=VDPWR}
C {devices/lab_pin.sym} 2120 -800 0 1 {name=l68 sig_type=std_logic lab=VDPWR}
C {sky130_fd_pr/pfet_01v8.sym} 2080 -620 0 0 {name=MPSW
W=1
L=1
nf=1
mult=1
ad="expr('int((@nf + 1)/2) * @W / @nf * 0.29')"
pd="expr('2*int((@nf + 1)/2) * (@W / @nf + 0.29)')"
as="expr('int((@nf + 2)/2) * @W / @nf * 0.29')"
ps="expr('2*int((@nf + 2)/2) * (@W / @nf + 0.29)')"
nrd="expr('0.29 / @W ')" nrs="expr('0.29 / @W ')"
sa=0 sb=0 sd=0
model=pfet_01v8
spiceprefix=X}
N 2100 -590 2100 -570 {lab=X}
C {devices/lab_pin.sym} 2100 -570 0 1 {name=l69 sig_type=std_logic lab=X}
N 2100 -650 2100 -670 {lab=PS}
C {devices/lab_pin.sym} 2100 -670 0 1 {name=l70 sig_type=std_logic lab=PS}
N 2060 -620 2040 -620 {lab=CHG_N}
C {devices/lab_pin.sym} 2040 -620 0 0 {name=l71 sig_type=std_logic lab=CHG_N}
N 2100 -620 2120 -620 {lab=VDPWR}
C {devices/lab_pin.sym} 2120 -620 0 1 {name=l72 sig_type=std_logic lab=VDPWR}
C {sky130_fd_pr/nfet_01v8.sym} 2080 -440 0 0 {name=MNSW
W=0.5
L=1
nf=1
mult=1
ad="expr('int((@nf + 1)/2) * @W / @nf * 0.29')"
pd="expr('2*int((@nf + 1)/2) * (@W / @nf + 0.29)')"
as="expr('int((@nf + 2)/2) * @W / @nf * 0.29')"
ps="expr('2*int((@nf + 2)/2) * (@W / @nf + 0.29)')"
nrd="expr('0.29 / @W ')" nrs="expr('0.29 / @W ')"
sa=0 sb=0 sd=0
model=nfet_01v8
spiceprefix=X}
N 2100 -470 2100 -490 {lab=X}
C {devices/lab_pin.sym} 2100 -490 0 1 {name=l73 sig_type=std_logic lab=X}
N 2100 -410 2100 -390 {lab=NS}
C {devices/lab_pin.sym} 2100 -390 0 1 {name=l74 sig_type=std_logic lab=NS}
N 2060 -440 2040 -440 {lab=CHG_N}
C {devices/lab_pin.sym} 2040 -440 0 0 {name=l75 sig_type=std_logic lab=CHG_N}
N 2100 -440 2120 -440 {lab=VGND}
C {devices/lab_pin.sym} 2120 -440 0 1 {name=l76 sig_type=std_logic lab=VGND}
C {sky130_fd_pr/nfet_01v8.sym} 2080 -260 0 0 {name=MN2
W=2
L=4
nf=1
mult=1
ad="expr('int((@nf + 1)/2) * @W / @nf * 0.29')"
pd="expr('2*int((@nf + 1)/2) * (@W / @nf + 0.29)')"
as="expr('int((@nf + 2)/2) * @W / @nf * 0.29')"
ps="expr('2*int((@nf + 2)/2) * (@W / @nf + 0.29)')"
nrd="expr('0.29 / @W ')" nrs="expr('0.29 / @W ')"
sa=0 sb=0 sd=0
model=nfet_01v8
spiceprefix=X}
N 2100 -290 2100 -310 {lab=NS}
C {devices/lab_pin.sym} 2100 -310 0 1 {name=l77 sig_type=std_logic lab=NS}
N 2100 -230 2100 -210 {lab=VGND}
C {devices/lab_pin.sym} 2100 -210 0 1 {name=l78 sig_type=std_logic lab=VGND}
N 2060 -260 2040 -260 {lab=NB}
C {devices/lab_pin.sym} 2040 -260 0 0 {name=l79 sig_type=std_logic lab=NB}
N 2100 -260 2120 -260 {lab=VGND}
C {devices/lab_pin.sym} 2120 -260 0 1 {name=l80 sig_type=std_logic lab=VGND}
C {sky130_fd_pr/nfet_01v8.sym} 2300 -440 0 0 {name=MNXOFF
W=0.5
L=1
nf=1
mult=1
ad="expr('int((@nf + 1)/2) * @W / @nf * 0.29')"
pd="expr('2*int((@nf + 1)/2) * (@W / @nf + 0.29)')"
as="expr('int((@nf + 2)/2) * @W / @nf * 0.29')"
ps="expr('2*int((@nf + 2)/2) * (@W / @nf + 0.29)')"
nrd="expr('0.29 / @W ')" nrs="expr('0.29 / @W ')"
sa=0 sb=0 sd=0
model=nfet_01v8
spiceprefix=X}
N 2320 -470 2320 -490 {lab=X}
C {devices/lab_pin.sym} 2320 -490 0 1 {name=l81 sig_type=std_logic lab=X}
N 2320 -410 2320 -390 {lab=VGND}
C {devices/lab_pin.sym} 2320 -390 0 1 {name=l82 sig_type=std_logic lab=VGND}
N 2280 -440 2260 -440 {lab=EN_N}
C {devices/lab_pin.sym} 2260 -440 0 0 {name=l83 sig_type=std_logic lab=EN_N}
N 2320 -440 2340 -440 {lab=VGND}
C {devices/lab_pin.sym} 2340 -440 0 1 {name=l84 sig_type=std_logic lab=VGND}
T {Schmitt trigger X -> Y (inverting)} 2520 -900 0 0 0.4 0.4 {}
C {sky130_fd_pr/pfet_01v8.sym} 2600 -800 0 0 {name=MS1
W=0.84
L=4
nf=1
mult=1
ad="expr('int((@nf + 1)/2) * @W / @nf * 0.29')"
pd="expr('2*int((@nf + 1)/2) * (@W / @nf + 0.29)')"
as="expr('int((@nf + 2)/2) * @W / @nf * 0.29')"
ps="expr('2*int((@nf + 2)/2) * (@W / @nf + 0.29)')"
nrd="expr('0.29 / @W ')" nrs="expr('0.29 / @W ')"
sa=0 sb=0 sd=0
model=pfet_01v8
spiceprefix=X}
N 2620 -770 2620 -750 {lab=SP}
C {devices/lab_pin.sym} 2620 -750 0 1 {name=l85 sig_type=std_logic lab=SP}
N 2620 -830 2620 -850 {lab=VDPWR}
C {devices/lab_pin.sym} 2620 -850 0 1 {name=l86 sig_type=std_logic lab=VDPWR}
N 2580 -800 2560 -800 {lab=X}
C {devices/lab_pin.sym} 2560 -800 0 0 {name=l87 sig_type=std_logic lab=X}
N 2620 -800 2640 -800 {lab=VDPWR}
C {devices/lab_pin.sym} 2640 -800 0 1 {name=l88 sig_type=std_logic lab=VDPWR}
C {sky130_fd_pr/pfet_01v8.sym} 2600 -620 0 0 {name=MS2
W=0.84
L=1
nf=1
mult=1
ad="expr('int((@nf + 1)/2) * @W / @nf * 0.29')"
pd="expr('2*int((@nf + 1)/2) * (@W / @nf + 0.29)')"
as="expr('int((@nf + 2)/2) * @W / @nf * 0.29')"
ps="expr('2*int((@nf + 2)/2) * (@W / @nf + 0.29)')"
nrd="expr('0.29 / @W ')" nrs="expr('0.29 / @W ')"
sa=0 sb=0 sd=0
model=pfet_01v8
spiceprefix=X}
N 2620 -590 2620 -570 {lab=Y}
C {devices/lab_pin.sym} 2620 -570 0 1 {name=l89 sig_type=std_logic lab=Y}
N 2620 -650 2620 -670 {lab=SP}
C {devices/lab_pin.sym} 2620 -670 0 1 {name=l90 sig_type=std_logic lab=SP}
N 2580 -620 2560 -620 {lab=X}
C {devices/lab_pin.sym} 2560 -620 0 0 {name=l91 sig_type=std_logic lab=X}
N 2620 -620 2640 -620 {lab=VDPWR}
C {devices/lab_pin.sym} 2640 -620 0 1 {name=l92 sig_type=std_logic lab=VDPWR}
C {sky130_fd_pr/pfet_01v8.sym} 2820 -620 0 0 {name=MS3
W=0.84
L=2
nf=1
mult=1
ad="expr('int((@nf + 1)/2) * @W / @nf * 0.29')"
pd="expr('2*int((@nf + 1)/2) * (@W / @nf + 0.29)')"
as="expr('int((@nf + 2)/2) * @W / @nf * 0.29')"
ps="expr('2*int((@nf + 2)/2) * (@W / @nf + 0.29)')"
nrd="expr('0.29 / @W ')" nrs="expr('0.29 / @W ')"
sa=0 sb=0 sd=0
model=pfet_01v8
spiceprefix=X}
N 2840 -590 2840 -570 {lab=VGND}
C {devices/lab_pin.sym} 2840 -570 0 1 {name=l93 sig_type=std_logic lab=VGND}
N 2840 -650 2840 -670 {lab=SP}
C {devices/lab_pin.sym} 2840 -670 0 1 {name=l94 sig_type=std_logic lab=SP}
N 2800 -620 2780 -620 {lab=Y}
C {devices/lab_pin.sym} 2780 -620 0 0 {name=l95 sig_type=std_logic lab=Y}
N 2840 -620 2860 -620 {lab=VDPWR}
C {devices/lab_pin.sym} 2860 -620 0 1 {name=l96 sig_type=std_logic lab=VDPWR}
C {sky130_fd_pr/nfet_01v8.sym} 2600 -440 0 0 {name=MS5
W=0.42
L=1
nf=1
mult=1
ad="expr('int((@nf + 1)/2) * @W / @nf * 0.29')"
pd="expr('2*int((@nf + 1)/2) * (@W / @nf + 0.29)')"
as="expr('int((@nf + 2)/2) * @W / @nf * 0.29')"
ps="expr('2*int((@nf + 2)/2) * (@W / @nf + 0.29)')"
nrd="expr('0.29 / @W ')" nrs="expr('0.29 / @W ')"
sa=0 sb=0 sd=0
model=nfet_01v8
spiceprefix=X}
N 2620 -470 2620 -490 {lab=Y}
C {devices/lab_pin.sym} 2620 -490 0 1 {name=l97 sig_type=std_logic lab=Y}
N 2620 -410 2620 -390 {lab=SN}
C {devices/lab_pin.sym} 2620 -390 0 1 {name=l98 sig_type=std_logic lab=SN}
N 2580 -440 2560 -440 {lab=X}
C {devices/lab_pin.sym} 2560 -440 0 0 {name=l99 sig_type=std_logic lab=X}
N 2620 -440 2640 -440 {lab=VGND}
C {devices/lab_pin.sym} 2640 -440 0 1 {name=l100 sig_type=std_logic lab=VGND}
C {sky130_fd_pr/nfet_01v8.sym} 2600 -260 0 0 {name=MS4
W=0.42
L=4
nf=1
mult=1
ad="expr('int((@nf + 1)/2) * @W / @nf * 0.29')"
pd="expr('2*int((@nf + 1)/2) * (@W / @nf + 0.29)')"
as="expr('int((@nf + 2)/2) * @W / @nf * 0.29')"
ps="expr('2*int((@nf + 2)/2) * (@W / @nf + 0.29)')"
nrd="expr('0.29 / @W ')" nrs="expr('0.29 / @W ')"
sa=0 sb=0 sd=0
model=nfet_01v8
spiceprefix=X}
N 2620 -290 2620 -310 {lab=SN}
C {devices/lab_pin.sym} 2620 -310 0 1 {name=l101 sig_type=std_logic lab=SN}
N 2620 -230 2620 -210 {lab=VGND}
C {devices/lab_pin.sym} 2620 -210 0 1 {name=l102 sig_type=std_logic lab=VGND}
N 2580 -260 2560 -260 {lab=X}
C {devices/lab_pin.sym} 2560 -260 0 0 {name=l103 sig_type=std_logic lab=X}
N 2620 -260 2640 -260 {lab=VGND}
C {devices/lab_pin.sym} 2640 -260 0 1 {name=l104 sig_type=std_logic lab=VGND}
C {sky130_fd_pr/nfet_01v8.sym} 2820 -440 0 0 {name=MS6
W=0.42
L=2
nf=1
mult=1
ad="expr('int((@nf + 1)/2) * @W / @nf * 0.29')"
pd="expr('2*int((@nf + 1)/2) * (@W / @nf + 0.29)')"
as="expr('int((@nf + 2)/2) * @W / @nf * 0.29')"
ps="expr('2*int((@nf + 2)/2) * (@W / @nf + 0.29)')"
nrd="expr('0.29 / @W ')" nrs="expr('0.29 / @W ')"
sa=0 sb=0 sd=0
model=nfet_01v8
spiceprefix=X}
N 2840 -470 2840 -490 {lab=VDPWR}
C {devices/lab_pin.sym} 2840 -490 0 1 {name=l105 sig_type=std_logic lab=VDPWR}
N 2840 -410 2840 -390 {lab=SN}
C {devices/lab_pin.sym} 2840 -390 0 1 {name=l106 sig_type=std_logic lab=SN}
N 2800 -440 2780 -440 {lab=Y}
C {devices/lab_pin.sym} 2780 -440 0 0 {name=l107 sig_type=std_logic lab=Y}
N 2840 -440 2860 -440 {lab=VGND}
C {devices/lab_pin.sym} 2860 -440 0 1 {name=l108 sig_type=std_logic lab=VGND}
T {Logic (sky130_fd_sc_hd)} 3080 -900 0 0 0.4 0.4 {}
C {sky130_stdcells/inv_1.sym} 3180 -800 0 0 {name=x1 VGND=VGND VNB=VGND VPB=VDPWR VPWR=VDPWR prefix=sky130_fd_sc_hd__ }
N 3140 -800 3120 -800 {lab=EN}
C {devices/lab_pin.sym} 3120 -800 0 0 {name=l109 sig_type=std_logic lab=EN}
N 3220 -800 3240 -800 {lab=EN_N}
C {devices/lab_pin.sym} 3240 -800 0 1 {name=l110 sig_type=std_logic lab=EN_N}
C {sky130_stdcells/inv_1.sym} 3180 -700 0 0 {name=x2 VGND=VGND VNB=VGND VPB=VDPWR VPWR=VDPWR prefix=sky130_fd_sc_hd__ }
N 3140 -700 3120 -700 {lab=RANGE}
C {devices/lab_pin.sym} 3120 -700 0 0 {name=l111 sig_type=std_logic lab=RANGE}
N 3220 -700 3240 -700 {lab=RANGE_N}
C {devices/lab_pin.sym} 3240 -700 0 1 {name=l112 sig_type=std_logic lab=RANGE_N}
C {sky130_stdcells/nand2_1.sym} 3200 -580 0 0 {name=x3 VGND=VGND VNB=VGND VPB=VDPWR VPWR=VDPWR prefix=sky130_fd_sc_hd__ }
N 3140 -600 3120 -600 {lab=EN}
C {devices/lab_pin.sym} 3120 -600 0 0 {name=l113 sig_type=std_logic lab=EN}
N 3140 -560 3120 -560 {lab=Y}
C {devices/lab_pin.sym} 3120 -560 0 0 {name=l114 sig_type=std_logic lab=Y}
N 3260 -580 3280 -580 {lab=CHG_N}
C {devices/lab_pin.sym} 3280 -580 0 1 {name=l115 sig_type=std_logic lab=CHG_N}
C {sky130_stdcells/buf_2.sym} 3180 -460 0 0 {name=x4 VGND=VGND VNB=VGND VPB=VDPWR VPWR=VDPWR prefix=sky130_fd_sc_hd__ }
N 3140 -460 3120 -460 {lab=CHG_N}
C {devices/lab_pin.sym} 3120 -460 0 0 {name=l116 sig_type=std_logic lab=CHG_N}
N 3220 -460 3240 -460 {lab=OSC}
C {devices/lab_pin.sym} 3240 -460 0 1 {name=l117 sig_type=std_logic lab=OSC}
C {devices/title.sym} 160 -100 0 0 {name=l0 author="Mikro Design"}
