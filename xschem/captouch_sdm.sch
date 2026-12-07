v {xschem version=3.4.8RC file_version=1.2}
G {}
K {}
V {}
S {}
E {}
T {captouch_sdm: self-capacitance sigma-delta modulator (charge balance, 1st order)} -40 -1260 0 0 0.6 0.6 {}
T {phi1 (P1): electrode X -> VGND, CC/CF tops -> VDPWR.   phi2 (P2): X -> S, selected CC -> S, CF -> S when BIT = 1.
The OTA (chopped, see below) holds S at VCM and integrates the net charge on CINT; the comparator + DFF give BIT.
RANGE[1:0] puts VCM on one divider tap: VDPWR / 6, 12, 24 or 48 (N), i.e. full scale x 1, 2.2, 4.6, 9.4.
Charge balance: density(BIT) = (Cx * VCM - CC * (VDPWR - VCM)) / (CF * (VDPWR - VCM)) = (Cx/pF * 5/(N-1) - COMP) / (GAIN + 1)
with CC = COMP * 0.2 pF, CF = (GAIN + 1) * 0.2 pF. Independent of VDPWR, temperature and clock rate.} -40 -1210 0 0 0.35 0.35 {}
C {devices/iopin.sym} 20 -1060 0 0 {name=p1 lab=VDPWR}
C {devices/iopin.sym} 20 -1030 0 0 {name=p2 lab=VGND}
C {devices/ipin.sym} 20 -1000 0 0 {name=p3 lab=EN}
C {devices/ipin.sym} 20 -970 0 0 {name=p4 lab=CLK}
C {devices/ipin.sym} 20 -940 0 0 {name=p5 lab=C0}
C {devices/ipin.sym} 20 -910 0 0 {name=p6 lab=C1}
C {devices/ipin.sym} 20 -880 0 0 {name=p7 lab=C2}
C {devices/ipin.sym} 20 -850 0 0 {name=p8 lab=C3}
C {devices/ipin.sym} 20 -820 0 0 {name=p9 lab=C4}
C {devices/ipin.sym} 20 -790 0 0 {name=p10 lab=G0}
C {devices/ipin.sym} 20 -760 0 0 {name=p11 lab=G1}
C {devices/ipin.sym} 20 -730 0 0 {name=p12 lab=R0}
C {devices/ipin.sym} 20 -700 0 0 {name=p13 lab=R1}
C {devices/iopin.sym} 20 -670 0 0 {name=p14 lab=X}
C {devices/opin.sym} 20 -640 0 0 {name=p15 lab=BIT}
T {Bias, VCM divider, OTA, comparator} 260 -1100 0 0 0.45 0.45 {}
C {sky130_fd_pr/pfet_01v8.sym} 300 -980 0 0 {name=MPEN
W=2
L=0.5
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
N 320 -950 320 -930 {lab=RT}
C {devices/lab_pin.sym} 320 -930 0 1 {name=l16 sig_type=std_logic lab=RT}
N 320 -1010 320 -1030 {lab=VDPWR}
C {devices/lab_pin.sym} 320 -1030 0 1 {name=l17 sig_type=std_logic lab=VDPWR}
N 280 -980 260 -980 {lab=EN_N}
C {devices/lab_pin.sym} 260 -980 0 0 {name=l18 sig_type=std_logic lab=EN_N}
N 320 -980 340 -980 {lab=VDPWR}
C {devices/lab_pin.sym} 340 -980 0 1 {name=l19 sig_type=std_logic lab=VDPWR}
C {sky130_fd_pr/nfet_01v8.sym} 520 -980 0 0 {name=MNB0
W=2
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
N 540 -1010 540 -1030 {lab=NB}
C {devices/lab_pin.sym} 540 -1030 0 1 {name=l20 sig_type=std_logic lab=NB}
N 540 -950 540 -930 {lab=VGND}
C {devices/lab_pin.sym} 540 -930 0 1 {name=l21 sig_type=std_logic lab=VGND}
N 500 -980 480 -980 {lab=NB}
C {devices/lab_pin.sym} 480 -980 0 0 {name=l22 sig_type=std_logic lab=NB}
N 540 -980 560 -980 {lab=VGND}
C {devices/lab_pin.sym} 560 -980 0 1 {name=l23 sig_type=std_logic lab=VGND}
C {sky130_fd_pr/nfet_01v8.sym} 740 -980 0 0 {name=MNOFF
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
N 760 -1010 760 -1030 {lab=NB}
C {devices/lab_pin.sym} 760 -1030 0 1 {name=l24 sig_type=std_logic lab=NB}
N 760 -950 760 -930 {lab=VGND}
C {devices/lab_pin.sym} 760 -930 0 1 {name=l25 sig_type=std_logic lab=VGND}
N 720 -980 700 -980 {lab=EN_N}
C {devices/lab_pin.sym} 700 -980 0 0 {name=l26 sig_type=std_logic lab=EN_N}
N 760 -980 780 -980 {lab=VGND}
C {devices/lab_pin.sym} 780 -980 0 1 {name=l27 sig_type=std_logic lab=VGND}
C {sky130_fd_pr/nfet_01v8.sym} 960 -980 0 0 {name=MNB1
W=3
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
N 980 -1010 980 -1030 {lab=PB}
C {devices/lab_pin.sym} 980 -1030 0 1 {name=l28 sig_type=std_logic lab=PB}
N 980 -950 980 -930 {lab=VGND}
C {devices/lab_pin.sym} 980 -930 0 1 {name=l29 sig_type=std_logic lab=VGND}
N 940 -980 920 -980 {lab=NB}
C {devices/lab_pin.sym} 920 -980 0 0 {name=l30 sig_type=std_logic lab=NB}
N 980 -980 1000 -980 {lab=VGND}
C {devices/lab_pin.sym} 1000 -980 0 1 {name=l31 sig_type=std_logic lab=VGND}
C {sky130_fd_pr/pfet_01v8.sym} 1180 -980 0 0 {name=MPB0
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
N 1200 -950 1200 -930 {lab=PB}
C {devices/lab_pin.sym} 1200 -930 0 1 {name=l32 sig_type=std_logic lab=PB}
N 1200 -1010 1200 -1030 {lab=VDPWR}
C {devices/lab_pin.sym} 1200 -1030 0 1 {name=l33 sig_type=std_logic lab=VDPWR}
N 1160 -980 1140 -980 {lab=PB}
C {devices/lab_pin.sym} 1140 -980 0 0 {name=l34 sig_type=std_logic lab=PB}
N 1200 -980 1220 -980 {lab=VDPWR}
C {devices/lab_pin.sym} 1220 -980 0 1 {name=l35 sig_type=std_logic lab=VDPWR}
C {sky130_fd_pr/pfet_01v8.sym} 1400 -980 0 0 {name=MPOFF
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
model=pfet_01v8
spiceprefix=X}
N 1420 -950 1420 -930 {lab=PB}
C {devices/lab_pin.sym} 1420 -930 0 1 {name=l36 sig_type=std_logic lab=PB}
N 1420 -1010 1420 -1030 {lab=VDPWR}
C {devices/lab_pin.sym} 1420 -1030 0 1 {name=l37 sig_type=std_logic lab=VDPWR}
N 1380 -980 1360 -980 {lab=EN}
C {devices/lab_pin.sym} 1360 -980 0 0 {name=l38 sig_type=std_logic lab=EN}
N 1420 -980 1440 -980 {lab=VDPWR}
C {devices/lab_pin.sym} 1440 -980 0 1 {name=l39 sig_type=std_logic lab=VDPWR}
C {sky130_fd_pr/pfet_01v8.sym} 1620 -980 0 0 {name=MPDV
W=2
L=0.5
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
N 1640 -950 1640 -930 {lab=DT}
C {devices/lab_pin.sym} 1640 -930 0 1 {name=l40 sig_type=std_logic lab=DT}
N 1640 -1010 1640 -1030 {lab=VDPWR}
C {devices/lab_pin.sym} 1640 -1030 0 1 {name=l41 sig_type=std_logic lab=VDPWR}
N 1600 -980 1580 -980 {lab=EN_N}
C {devices/lab_pin.sym} 1580 -980 0 0 {name=l42 sig_type=std_logic lab=EN_N}
N 1640 -980 1660 -980 {lab=VDPWR}
C {devices/lab_pin.sym} 1660 -980 0 1 {name=l43 sig_type=std_logic lab=VDPWR}
C {sky130_fd_pr/nfet_01v8.sym} 1840 -980 0 0 {name=MR0
W=1
L=0.5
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
N 1860 -1010 1860 -1030 {lab=V6}
C {devices/lab_pin.sym} 1860 -1030 0 1 {name=l44 sig_type=std_logic lab=V6}
N 1860 -950 1860 -930 {lab=VCM}
C {devices/lab_pin.sym} 1860 -930 0 1 {name=l45 sig_type=std_logic lab=VCM}
N 1820 -980 1800 -980 {lab=SL0}
C {devices/lab_pin.sym} 1800 -980 0 0 {name=l46 sig_type=std_logic lab=SL0}
N 1860 -980 1880 -980 {lab=VGND}
C {devices/lab_pin.sym} 1880 -980 0 1 {name=l47 sig_type=std_logic lab=VGND}
C {sky130_fd_pr/nfet_01v8.sym} 300 -780 0 0 {name=MR1
W=1
L=0.5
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
N 320 -810 320 -830 {lab=V12}
C {devices/lab_pin.sym} 320 -830 0 1 {name=l48 sig_type=std_logic lab=V12}
N 320 -750 320 -730 {lab=VCM}
C {devices/lab_pin.sym} 320 -730 0 1 {name=l49 sig_type=std_logic lab=VCM}
N 280 -780 260 -780 {lab=SL1}
C {devices/lab_pin.sym} 260 -780 0 0 {name=l50 sig_type=std_logic lab=SL1}
N 320 -780 340 -780 {lab=VGND}
C {devices/lab_pin.sym} 340 -780 0 1 {name=l51 sig_type=std_logic lab=VGND}
C {sky130_fd_pr/nfet_01v8.sym} 520 -780 0 0 {name=MR2
W=1
L=0.5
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
N 540 -810 540 -830 {lab=V24}
C {devices/lab_pin.sym} 540 -830 0 1 {name=l52 sig_type=std_logic lab=V24}
N 540 -750 540 -730 {lab=VCM}
C {devices/lab_pin.sym} 540 -730 0 1 {name=l53 sig_type=std_logic lab=VCM}
N 500 -780 480 -780 {lab=SL2}
C {devices/lab_pin.sym} 480 -780 0 0 {name=l54 sig_type=std_logic lab=SL2}
N 540 -780 560 -780 {lab=VGND}
C {devices/lab_pin.sym} 560 -780 0 1 {name=l55 sig_type=std_logic lab=VGND}
C {sky130_fd_pr/nfet_01v8.sym} 740 -780 0 0 {name=MR3
W=1
L=0.5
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
N 760 -810 760 -830 {lab=V48}
C {devices/lab_pin.sym} 760 -830 0 1 {name=l56 sig_type=std_logic lab=V48}
N 760 -750 760 -730 {lab=VCM}
C {devices/lab_pin.sym} 760 -730 0 1 {name=l57 sig_type=std_logic lab=VCM}
N 720 -780 700 -780 {lab=SL3}
C {devices/lab_pin.sym} 700 -780 0 0 {name=l58 sig_type=std_logic lab=SL3}
N 760 -780 780 -780 {lab=VGND}
C {devices/lab_pin.sym} 780 -780 0 1 {name=l59 sig_type=std_logic lab=VGND}
C {sky130_fd_pr/pfet_01v8.sym} 960 -780 0 0 {name=MP5
W=8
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
N 980 -750 980 -730 {lab=TAIL}
C {devices/lab_pin.sym} 980 -730 0 1 {name=l60 sig_type=std_logic lab=TAIL}
N 980 -810 980 -830 {lab=VDPWR}
C {devices/lab_pin.sym} 980 -830 0 1 {name=l61 sig_type=std_logic lab=VDPWR}
N 940 -780 920 -780 {lab=PB}
C {devices/lab_pin.sym} 920 -780 0 0 {name=l62 sig_type=std_logic lab=PB}
N 980 -780 1000 -780 {lab=VDPWR}
C {devices/lab_pin.sym} 1000 -780 0 1 {name=l63 sig_type=std_logic lab=VDPWR}
C {sky130_fd_pr/pfet_01v8.sym} 1180 -780 0 0 {name=MP1
W=8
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
N 1200 -750 1200 -730 {lab=N1}
C {devices/lab_pin.sym} 1200 -730 0 1 {name=l64 sig_type=std_logic lab=N1}
N 1200 -810 1200 -830 {lab=TAIL}
C {devices/lab_pin.sym} 1200 -830 0 1 {name=l65 sig_type=std_logic lab=TAIL}
N 1160 -780 1140 -780 {lab=GP1}
C {devices/lab_pin.sym} 1140 -780 0 0 {name=l66 sig_type=std_logic lab=GP1}
N 1200 -780 1220 -780 {lab=VDPWR}
C {devices/lab_pin.sym} 1220 -780 0 1 {name=l67 sig_type=std_logic lab=VDPWR}
C {sky130_fd_pr/pfet_01v8.sym} 1400 -780 0 0 {name=MP2
W=8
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
N 1420 -750 1420 -730 {lab=N2}
C {devices/lab_pin.sym} 1420 -730 0 1 {name=l68 sig_type=std_logic lab=N2}
N 1420 -810 1420 -830 {lab=TAIL}
C {devices/lab_pin.sym} 1420 -830 0 1 {name=l69 sig_type=std_logic lab=TAIL}
N 1380 -780 1360 -780 {lab=GP2}
C {devices/lab_pin.sym} 1360 -780 0 0 {name=l70 sig_type=std_logic lab=GP2}
N 1420 -780 1440 -780 {lab=VDPWR}
C {devices/lab_pin.sym} 1440 -780 0 1 {name=l71 sig_type=std_logic lab=VDPWR}
C {sky130_fd_pr/nfet_01v8.sym} 1620 -780 0 0 {name=MN3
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
model=nfet_01v8
spiceprefix=X}
N 1640 -810 1640 -830 {lab=N1}
C {devices/lab_pin.sym} 1640 -830 0 1 {name=l72 sig_type=std_logic lab=N1}
N 1640 -750 1640 -730 {lab=VGND}
C {devices/lab_pin.sym} 1640 -730 0 1 {name=l73 sig_type=std_logic lab=VGND}
N 1600 -780 1580 -780 {lab=NG}
C {devices/lab_pin.sym} 1580 -780 0 0 {name=l74 sig_type=std_logic lab=NG}
N 1640 -780 1660 -780 {lab=VGND}
C {devices/lab_pin.sym} 1660 -780 0 1 {name=l75 sig_type=std_logic lab=VGND}
C {sky130_fd_pr/nfet_01v8.sym} 1840 -780 0 0 {name=MN4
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
model=nfet_01v8
spiceprefix=X}
N 1860 -810 1860 -830 {lab=N2}
C {devices/lab_pin.sym} 1860 -830 0 1 {name=l76 sig_type=std_logic lab=N2}
N 1860 -750 1860 -730 {lab=VGND}
C {devices/lab_pin.sym} 1860 -730 0 1 {name=l77 sig_type=std_logic lab=VGND}
N 1820 -780 1800 -780 {lab=NG}
C {devices/lab_pin.sym} 1800 -780 0 0 {name=l78 sig_type=std_logic lab=NG}
N 1860 -780 1880 -780 {lab=VGND}
C {devices/lab_pin.sym} 1880 -780 0 1 {name=l79 sig_type=std_logic lab=VGND}
C {sky130_fd_pr/nfet_01v8.sym} 300 -580 0 0 {name=MN6
W=8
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
N 320 -610 320 -630 {lab=OUT}
C {devices/lab_pin.sym} 320 -630 0 1 {name=l80 sig_type=std_logic lab=OUT}
N 320 -550 320 -530 {lab=VGND}
C {devices/lab_pin.sym} 320 -530 0 1 {name=l81 sig_type=std_logic lab=VGND}
N 280 -580 260 -580 {lab=N2X}
C {devices/lab_pin.sym} 260 -580 0 0 {name=l82 sig_type=std_logic lab=N2X}
N 320 -580 340 -580 {lab=VGND}
C {devices/lab_pin.sym} 340 -580 0 1 {name=l83 sig_type=std_logic lab=VGND}
C {sky130_fd_pr/pfet_01v8.sym} 520 -580 0 0 {name=MP7
W=8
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
N 540 -550 540 -530 {lab=OUT}
C {devices/lab_pin.sym} 540 -530 0 1 {name=l84 sig_type=std_logic lab=OUT}
N 540 -610 540 -630 {lab=VDPWR}
C {devices/lab_pin.sym} 540 -630 0 1 {name=l85 sig_type=std_logic lab=VDPWR}
N 500 -580 480 -580 {lab=PB}
C {devices/lab_pin.sym} 480 -580 0 0 {name=l86 sig_type=std_logic lab=PB}
N 540 -580 560 -580 {lab=VDPWR}
C {devices/lab_pin.sym} 560 -580 0 1 {name=l87 sig_type=std_logic lab=VDPWR}
C {sky130_fd_pr/nfet_01v8.sym} 740 -580 0 0 {name=MNZ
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
model=nfet_01v8
spiceprefix=X}
N 760 -610 760 -630 {lab=NZ}
C {devices/lab_pin.sym} 760 -630 0 1 {name=l88 sig_type=std_logic lab=NZ}
N 760 -550 760 -530 {lab=N2X}
C {devices/lab_pin.sym} 760 -530 0 1 {name=l89 sig_type=std_logic lab=N2X}
N 720 -580 700 -580 {lab=VDPWR}
C {devices/lab_pin.sym} 700 -580 0 0 {name=l90 sig_type=std_logic lab=VDPWR}
N 760 -580 780 -580 {lab=VGND}
C {devices/lab_pin.sym} 780 -580 0 1 {name=l91 sig_type=std_logic lab=VGND}
C {sky130_fd_pr/pfet_01v8.sym} 960 -580 0 0 {name=MCP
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
model=pfet_01v8
spiceprefix=X}
N 980 -550 980 -530 {lab=CMPN}
C {devices/lab_pin.sym} 980 -530 0 1 {name=l92 sig_type=std_logic lab=CMPN}
N 980 -610 980 -630 {lab=VDPWR}
C {devices/lab_pin.sym} 980 -630 0 1 {name=l93 sig_type=std_logic lab=VDPWR}
N 940 -580 920 -580 {lab=OUT}
C {devices/lab_pin.sym} 920 -580 0 0 {name=l94 sig_type=std_logic lab=OUT}
N 980 -580 1000 -580 {lab=VDPWR}
C {devices/lab_pin.sym} 1000 -580 0 1 {name=l95 sig_type=std_logic lab=VDPWR}
C {sky130_fd_pr/nfet_01v8.sym} 1180 -580 0 0 {name=MCN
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
N 1200 -610 1200 -630 {lab=CMPN}
C {devices/lab_pin.sym} 1200 -630 0 1 {name=l96 sig_type=std_logic lab=CMPN}
N 1200 -550 1200 -530 {lab=VGND}
C {devices/lab_pin.sym} 1200 -530 0 1 {name=l97 sig_type=std_logic lab=VGND}
N 1160 -580 1140 -580 {lab=OUT}
C {devices/lab_pin.sym} 1140 -580 0 0 {name=l98 sig_type=std_logic lab=OUT}
N 1200 -580 1220 -580 {lab=VGND}
C {devices/lab_pin.sym} 1220 -580 0 1 {name=l99 sig_type=std_logic lab=VGND}
C {sky130_fd_pr/nfet_01v8.sym} 1400 -580 0 0 {name=MNOUT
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
N 1420 -610 1420 -630 {lab=OUT}
C {devices/lab_pin.sym} 1420 -630 0 1 {name=l100 sig_type=std_logic lab=OUT}
N 1420 -550 1420 -530 {lab=VGND}
C {devices/lab_pin.sym} 1420 -530 0 1 {name=l101 sig_type=std_logic lab=VGND}
N 1380 -580 1360 -580 {lab=EN_N}
C {devices/lab_pin.sym} 1360 -580 0 0 {name=l102 sig_type=std_logic lab=EN_N}
N 1420 -580 1440 -580 {lab=VGND}
C {devices/lab_pin.sym} 1440 -580 0 1 {name=l103 sig_type=std_logic lab=VGND}
C {sky130_fd_pr/nfet_01v8.sym} 1620 -580 0 0 {name=MNSOFF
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
N 1640 -610 1640 -630 {lab=S}
C {devices/lab_pin.sym} 1640 -630 0 1 {name=l104 sig_type=std_logic lab=S}
N 1640 -550 1640 -530 {lab=VGND}
C {devices/lab_pin.sym} 1640 -530 0 1 {name=l105 sig_type=std_logic lab=VGND}
N 1600 -580 1580 -580 {lab=EN_N}
C {devices/lab_pin.sym} 1580 -580 0 0 {name=l106 sig_type=std_logic lab=EN_N}
N 1640 -580 1660 -580 {lab=VGND}
C {devices/lab_pin.sym} 1660 -580 0 1 {name=l107 sig_type=std_logic lab=VGND}
T {Electrode and charge switches} 2220 -1100 0 0 0.45 0.45 {}
C {sky130_fd_pr/nfet_01v8.sym} 2260 -980 0 0 {name=MXD
W=4
L=0.15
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
N 2280 -1010 2280 -1030 {lab=X}
C {devices/lab_pin.sym} 2280 -1030 0 1 {name=l108 sig_type=std_logic lab=X}
N 2280 -950 2280 -930 {lab=VGND}
C {devices/lab_pin.sym} 2280 -930 0 1 {name=l109 sig_type=std_logic lab=VGND}
N 2240 -980 2220 -980 {lab=P1}
C {devices/lab_pin.sym} 2220 -980 0 0 {name=l110 sig_type=std_logic lab=P1}
N 2280 -980 2300 -980 {lab=VGND}
C {devices/lab_pin.sym} 2300 -980 0 1 {name=l111 sig_type=std_logic lab=VGND}
C {sky130_fd_pr/nfet_01v8.sym} 2480 -980 0 0 {name=MXT
W=4
L=0.15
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
N 2500 -1010 2500 -1030 {lab=X}
C {devices/lab_pin.sym} 2500 -1030 0 1 {name=l112 sig_type=std_logic lab=X}
N 2500 -950 2500 -930 {lab=S}
C {devices/lab_pin.sym} 2500 -930 0 1 {name=l113 sig_type=std_logic lab=S}
N 2460 -980 2440 -980 {lab=P2}
C {devices/lab_pin.sym} 2440 -980 0 0 {name=l114 sig_type=std_logic lab=P2}
N 2500 -980 2520 -980 {lab=VGND}
C {devices/lab_pin.sym} 2520 -980 0 1 {name=l115 sig_type=std_logic lab=VGND}
C {sky130_fd_pr/pfet_01v8.sym} 2700 -980 0 0 {name=MPC0
W=0.84
L=0.5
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
N 2720 -950 2720 -930 {lab=CT0}
C {devices/lab_pin.sym} 2720 -930 0 1 {name=l116 sig_type=std_logic lab=CT0}
N 2720 -1010 2720 -1030 {lab=VDPWR}
C {devices/lab_pin.sym} 2720 -1030 0 1 {name=l117 sig_type=std_logic lab=VDPWR}
N 2680 -980 2660 -980 {lab=P1B}
C {devices/lab_pin.sym} 2660 -980 0 0 {name=l118 sig_type=std_logic lab=P1B}
N 2720 -980 2740 -980 {lab=VDPWR}
C {devices/lab_pin.sym} 2740 -980 0 1 {name=l119 sig_type=std_logic lab=VDPWR}
C {sky130_fd_pr/pfet_01v8.sym} 2920 -980 0 0 {name=MPC1
W=0.84
L=0.5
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
N 2940 -950 2940 -930 {lab=CT1}
C {devices/lab_pin.sym} 2940 -930 0 1 {name=l120 sig_type=std_logic lab=CT1}
N 2940 -1010 2940 -1030 {lab=VDPWR}
C {devices/lab_pin.sym} 2940 -1030 0 1 {name=l121 sig_type=std_logic lab=VDPWR}
N 2900 -980 2880 -980 {lab=P1B}
C {devices/lab_pin.sym} 2880 -980 0 0 {name=l122 sig_type=std_logic lab=P1B}
N 2940 -980 2960 -980 {lab=VDPWR}
C {devices/lab_pin.sym} 2960 -980 0 1 {name=l123 sig_type=std_logic lab=VDPWR}
C {sky130_fd_pr/pfet_01v8.sym} 3140 -980 0 0 {name=MPC2
W=0.84
L=0.5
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
N 3160 -950 3160 -930 {lab=CT2}
C {devices/lab_pin.sym} 3160 -930 0 1 {name=l124 sig_type=std_logic lab=CT2}
N 3160 -1010 3160 -1030 {lab=VDPWR}
C {devices/lab_pin.sym} 3160 -1030 0 1 {name=l125 sig_type=std_logic lab=VDPWR}
N 3120 -980 3100 -980 {lab=P1B}
C {devices/lab_pin.sym} 3100 -980 0 0 {name=l126 sig_type=std_logic lab=P1B}
N 3160 -980 3180 -980 {lab=VDPWR}
C {devices/lab_pin.sym} 3180 -980 0 1 {name=l127 sig_type=std_logic lab=VDPWR}
C {sky130_fd_pr/pfet_01v8.sym} 3360 -980 0 0 {name=MPC3
W=0.84
L=0.5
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
N 3380 -950 3380 -930 {lab=CT3}
C {devices/lab_pin.sym} 3380 -930 0 1 {name=l128 sig_type=std_logic lab=CT3}
N 3380 -1010 3380 -1030 {lab=VDPWR}
C {devices/lab_pin.sym} 3380 -1030 0 1 {name=l129 sig_type=std_logic lab=VDPWR}
N 3340 -980 3320 -980 {lab=P1B}
C {devices/lab_pin.sym} 3320 -980 0 0 {name=l130 sig_type=std_logic lab=P1B}
N 3380 -980 3400 -980 {lab=VDPWR}
C {devices/lab_pin.sym} 3400 -980 0 1 {name=l131 sig_type=std_logic lab=VDPWR}
C {sky130_fd_pr/pfet_01v8.sym} 3580 -980 0 0 {name=MPC4
W=0.84
L=0.5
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
N 3600 -950 3600 -930 {lab=CT4}
C {devices/lab_pin.sym} 3600 -930 0 1 {name=l132 sig_type=std_logic lab=CT4}
N 3600 -1010 3600 -1030 {lab=VDPWR}
C {devices/lab_pin.sym} 3600 -1030 0 1 {name=l133 sig_type=std_logic lab=VDPWR}
N 3560 -980 3540 -980 {lab=P1B}
C {devices/lab_pin.sym} 3540 -980 0 0 {name=l134 sig_type=std_logic lab=P1B}
N 3600 -980 3620 -980 {lab=VDPWR}
C {devices/lab_pin.sym} 3620 -980 0 1 {name=l135 sig_type=std_logic lab=VDPWR}
C {sky130_fd_pr/nfet_01v8.sym} 3800 -980 0 0 {name=MNC0
W=0.84
L=0.15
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
N 3820 -1010 3820 -1030 {lab=CT0}
C {devices/lab_pin.sym} 3820 -1030 0 1 {name=l136 sig_type=std_logic lab=CT0}
N 3820 -950 3820 -930 {lab=S}
C {devices/lab_pin.sym} 3820 -930 0 1 {name=l137 sig_type=std_logic lab=S}
N 3780 -980 3760 -980 {lab=TC0}
C {devices/lab_pin.sym} 3760 -980 0 0 {name=l138 sig_type=std_logic lab=TC0}
N 3820 -980 3840 -980 {lab=VGND}
C {devices/lab_pin.sym} 3840 -980 0 1 {name=l139 sig_type=std_logic lab=VGND}
C {sky130_fd_pr/nfet_01v8.sym} 2260 -780 0 0 {name=MNC1
W=0.84
L=0.15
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
N 2280 -810 2280 -830 {lab=CT1}
C {devices/lab_pin.sym} 2280 -830 0 1 {name=l140 sig_type=std_logic lab=CT1}
N 2280 -750 2280 -730 {lab=S}
C {devices/lab_pin.sym} 2280 -730 0 1 {name=l141 sig_type=std_logic lab=S}
N 2240 -780 2220 -780 {lab=TC1}
C {devices/lab_pin.sym} 2220 -780 0 0 {name=l142 sig_type=std_logic lab=TC1}
N 2280 -780 2300 -780 {lab=VGND}
C {devices/lab_pin.sym} 2300 -780 0 1 {name=l143 sig_type=std_logic lab=VGND}
C {sky130_fd_pr/nfet_01v8.sym} 2480 -780 0 0 {name=MNC2
W=0.84
L=0.15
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
N 2500 -810 2500 -830 {lab=CT2}
C {devices/lab_pin.sym} 2500 -830 0 1 {name=l144 sig_type=std_logic lab=CT2}
N 2500 -750 2500 -730 {lab=S}
C {devices/lab_pin.sym} 2500 -730 0 1 {name=l145 sig_type=std_logic lab=S}
N 2460 -780 2440 -780 {lab=TC2}
C {devices/lab_pin.sym} 2440 -780 0 0 {name=l146 sig_type=std_logic lab=TC2}
N 2500 -780 2520 -780 {lab=VGND}
C {devices/lab_pin.sym} 2520 -780 0 1 {name=l147 sig_type=std_logic lab=VGND}
C {sky130_fd_pr/nfet_01v8.sym} 2700 -780 0 0 {name=MNC3
W=0.84
L=0.15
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
N 2720 -810 2720 -830 {lab=CT3}
C {devices/lab_pin.sym} 2720 -830 0 1 {name=l148 sig_type=std_logic lab=CT3}
N 2720 -750 2720 -730 {lab=S}
C {devices/lab_pin.sym} 2720 -730 0 1 {name=l149 sig_type=std_logic lab=S}
N 2680 -780 2660 -780 {lab=TC3}
C {devices/lab_pin.sym} 2660 -780 0 0 {name=l150 sig_type=std_logic lab=TC3}
N 2720 -780 2740 -780 {lab=VGND}
C {devices/lab_pin.sym} 2740 -780 0 1 {name=l151 sig_type=std_logic lab=VGND}
C {sky130_fd_pr/nfet_01v8.sym} 2920 -780 0 0 {name=MNC4
W=0.84
L=0.15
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
N 2940 -810 2940 -830 {lab=CT4}
C {devices/lab_pin.sym} 2940 -830 0 1 {name=l152 sig_type=std_logic lab=CT4}
N 2940 -750 2940 -730 {lab=S}
C {devices/lab_pin.sym} 2940 -730 0 1 {name=l153 sig_type=std_logic lab=S}
N 2900 -780 2880 -780 {lab=TC4}
C {devices/lab_pin.sym} 2880 -780 0 0 {name=l154 sig_type=std_logic lab=TC4}
N 2940 -780 2960 -780 {lab=VGND}
C {devices/lab_pin.sym} 2960 -780 0 1 {name=l155 sig_type=std_logic lab=VGND}
C {sky130_fd_pr/pfet_01v8.sym} 3140 -780 0 0 {name=MPF0
W=0.84
L=0.5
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
N 3160 -750 3160 -730 {lab=FT0}
C {devices/lab_pin.sym} 3160 -730 0 1 {name=l156 sig_type=std_logic lab=FT0}
N 3160 -810 3160 -830 {lab=VDPWR}
C {devices/lab_pin.sym} 3160 -830 0 1 {name=l157 sig_type=std_logic lab=VDPWR}
N 3120 -780 3100 -780 {lab=P1B}
C {devices/lab_pin.sym} 3100 -780 0 0 {name=l158 sig_type=std_logic lab=P1B}
N 3160 -780 3180 -780 {lab=VDPWR}
C {devices/lab_pin.sym} 3180 -780 0 1 {name=l159 sig_type=std_logic lab=VDPWR}
C {sky130_fd_pr/pfet_01v8.sym} 3360 -780 0 0 {name=MPF1
W=0.84
L=0.5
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
N 3380 -750 3380 -730 {lab=FT1}
C {devices/lab_pin.sym} 3380 -730 0 1 {name=l160 sig_type=std_logic lab=FT1}
N 3380 -810 3380 -830 {lab=VDPWR}
C {devices/lab_pin.sym} 3380 -830 0 1 {name=l161 sig_type=std_logic lab=VDPWR}
N 3340 -780 3320 -780 {lab=P1B}
C {devices/lab_pin.sym} 3320 -780 0 0 {name=l162 sig_type=std_logic lab=P1B}
N 3380 -780 3400 -780 {lab=VDPWR}
C {devices/lab_pin.sym} 3400 -780 0 1 {name=l163 sig_type=std_logic lab=VDPWR}
C {sky130_fd_pr/pfet_01v8.sym} 3580 -780 0 0 {name=MPF2
W=0.84
L=0.5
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
N 3600 -750 3600 -730 {lab=FT2}
C {devices/lab_pin.sym} 3600 -730 0 1 {name=l164 sig_type=std_logic lab=FT2}
N 3600 -810 3600 -830 {lab=VDPWR}
C {devices/lab_pin.sym} 3600 -830 0 1 {name=l165 sig_type=std_logic lab=VDPWR}
N 3560 -780 3540 -780 {lab=P1B}
C {devices/lab_pin.sym} 3540 -780 0 0 {name=l166 sig_type=std_logic lab=P1B}
N 3600 -780 3620 -780 {lab=VDPWR}
C {devices/lab_pin.sym} 3620 -780 0 1 {name=l167 sig_type=std_logic lab=VDPWR}
C {sky130_fd_pr/nfet_01v8.sym} 3800 -780 0 0 {name=MNF0
W=0.84
L=0.15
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
N 3820 -810 3820 -830 {lab=FT0}
C {devices/lab_pin.sym} 3820 -830 0 1 {name=l168 sig_type=std_logic lab=FT0}
N 3820 -750 3820 -730 {lab=S}
C {devices/lab_pin.sym} 3820 -730 0 1 {name=l169 sig_type=std_logic lab=S}
N 3780 -780 3760 -780 {lab=TF0}
C {devices/lab_pin.sym} 3760 -780 0 0 {name=l170 sig_type=std_logic lab=TF0}
N 3820 -780 3840 -780 {lab=VGND}
C {devices/lab_pin.sym} 3840 -780 0 1 {name=l171 sig_type=std_logic lab=VGND}
C {sky130_fd_pr/nfet_01v8.sym} 2260 -580 0 0 {name=MNF1
W=0.84
L=0.15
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
N 2280 -610 2280 -630 {lab=FT1}
C {devices/lab_pin.sym} 2280 -630 0 1 {name=l172 sig_type=std_logic lab=FT1}
N 2280 -550 2280 -530 {lab=S}
C {devices/lab_pin.sym} 2280 -530 0 1 {name=l173 sig_type=std_logic lab=S}
N 2240 -580 2220 -580 {lab=TF1}
C {devices/lab_pin.sym} 2220 -580 0 0 {name=l174 sig_type=std_logic lab=TF1}
N 2280 -580 2300 -580 {lab=VGND}
C {devices/lab_pin.sym} 2300 -580 0 1 {name=l175 sig_type=std_logic lab=VGND}
C {sky130_fd_pr/nfet_01v8.sym} 2480 -580 0 0 {name=MNF2
W=0.84
L=0.15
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
N 2500 -610 2500 -630 {lab=FT2}
C {devices/lab_pin.sym} 2500 -630 0 1 {name=l176 sig_type=std_logic lab=FT2}
N 2500 -550 2500 -530 {lab=S}
C {devices/lab_pin.sym} 2500 -530 0 1 {name=l177 sig_type=std_logic lab=S}
N 2460 -580 2440 -580 {lab=TF2}
C {devices/lab_pin.sym} 2440 -580 0 0 {name=l178 sig_type=std_logic lab=TF2}
N 2500 -580 2520 -580 {lab=VGND}
C {devices/lab_pin.sym} 2520 -580 0 1 {name=l179 sig_type=std_logic lab=VGND}
T {Resistors (xhigh_po 0.35 um). RREF: 24 x L 10 in series (about 1.77 Mohm)} 300 -200 0 0 0.45 0.45 {}
C {sky130_fd_pr/res_xhigh_po_0p35.sym} 340 -80 0 0 {name=RREF_0
L=10
model=res_xhigh_po_0p35
spiceprefix=X
mult=1}
N 340 -110 340 -130 {lab=RT}
C {devices/lab_pin.sym} 340 -130 0 1 {name=l180 sig_type=std_logic lab=RT}
N 340 -50 340 -30 {lab=RR1}
C {devices/lab_pin.sym} 340 -30 0 1 {name=l181 sig_type=std_logic lab=RR1}
N 320 -80 300 -80 {lab=VGND}
C {devices/lab_pin.sym} 300 -80 0 0 {name=l182 sig_type=std_logic lab=VGND}
C {sky130_fd_pr/res_xhigh_po_0p35.sym} 460 -80 0 0 {name=RREF_1
L=10
model=res_xhigh_po_0p35
spiceprefix=X
mult=1}
N 460 -110 460 -130 {lab=RR1}
C {devices/lab_pin.sym} 460 -130 0 1 {name=l183 sig_type=std_logic lab=RR1}
N 460 -50 460 -30 {lab=RR2}
C {devices/lab_pin.sym} 460 -30 0 1 {name=l184 sig_type=std_logic lab=RR2}
N 440 -80 420 -80 {lab=VGND}
C {devices/lab_pin.sym} 420 -80 0 0 {name=l185 sig_type=std_logic lab=VGND}
C {sky130_fd_pr/res_xhigh_po_0p69.sym} 580 -80 0 0 {name=RDIV_0
L=34.1
model=res_xhigh_po_0p69
spiceprefix=X
mult=1}
N 580 -110 580 -130 {lab=DT}
C {devices/lab_pin.sym} 580 -130 0 1 {name=l186 sig_type=std_logic lab=DT}
N 580 -50 580 -30 {lab=RD1}
C {devices/lab_pin.sym} 580 -30 0 1 {name=l187 sig_type=std_logic lab=RD1}
N 560 -80 540 -80 {lab=VGND}
C {devices/lab_pin.sym} 540 -80 0 0 {name=l188 sig_type=std_logic lab=VGND}
C {sky130_fd_pr/res_xhigh_po_0p69.sym} 700 -80 0 0 {name=RDIV_1
L=34.1
model=res_xhigh_po_0p69
spiceprefix=X
mult=1}
N 700 -110 700 -130 {lab=RD1}
C {devices/lab_pin.sym} 700 -130 0 1 {name=l189 sig_type=std_logic lab=RD1}
N 700 -50 700 -30 {lab=RD2}
C {devices/lab_pin.sym} 700 -30 0 1 {name=l190 sig_type=std_logic lab=RD2}
N 680 -80 660 -80 {lab=VGND}
C {devices/lab_pin.sym} 660 -80 0 0 {name=l191 sig_type=std_logic lab=VGND}
C {sky130_fd_pr/res_xhigh_po_0p69.sym} 820 -80 0 0 {name=RDIV_2
L=34.1
model=res_xhigh_po_0p69
spiceprefix=X
mult=1}
N 820 -110 820 -130 {lab=RD2}
C {devices/lab_pin.sym} 820 -130 0 1 {name=l192 sig_type=std_logic lab=RD2}
N 820 -50 820 -30 {lab=RD3}
C {devices/lab_pin.sym} 820 -30 0 1 {name=l193 sig_type=std_logic lab=RD3}
N 800 -80 780 -80 {lab=VGND}
C {devices/lab_pin.sym} 780 -80 0 0 {name=l194 sig_type=std_logic lab=VGND}
C {sky130_fd_pr/res_xhigh_po_0p69.sym} 940 -80 0 0 {name=RDIV_3
L=34.1
model=res_xhigh_po_0p69
spiceprefix=X
mult=1}
N 940 -110 940 -130 {lab=RD3}
C {devices/lab_pin.sym} 940 -130 0 1 {name=l195 sig_type=std_logic lab=RD3}
N 940 -50 940 -30 {lab=RD4}
C {devices/lab_pin.sym} 940 -30 0 1 {name=l196 sig_type=std_logic lab=RD4}
N 920 -80 900 -80 {lab=VGND}
C {devices/lab_pin.sym} 900 -80 0 0 {name=l197 sig_type=std_logic lab=VGND}
C {sky130_fd_pr/res_xhigh_po_0p69.sym} 1060 -80 0 0 {name=RDIV_4
L=34.1
model=res_xhigh_po_0p69
spiceprefix=X
mult=1}
N 1060 -110 1060 -130 {lab=RD4}
C {devices/lab_pin.sym} 1060 -130 0 1 {name=l198 sig_type=std_logic lab=RD4}
N 1060 -50 1060 -30 {lab=RD5}
C {devices/lab_pin.sym} 1060 -30 0 1 {name=l199 sig_type=std_logic lab=RD5}
N 1040 -80 1020 -80 {lab=VGND}
C {devices/lab_pin.sym} 1020 -80 0 0 {name=l200 sig_type=std_logic lab=VGND}
C {sky130_fd_pr/res_xhigh_po_0p69.sym} 1180 -80 0 0 {name=RDIV_5
L=34.1
model=res_xhigh_po_0p69
spiceprefix=X
mult=1}
N 1180 -110 1180 -130 {lab=RD5}
C {devices/lab_pin.sym} 1180 -130 0 1 {name=l201 sig_type=std_logic lab=RD5}
N 1180 -50 1180 -30 {lab=RD6}
C {devices/lab_pin.sym} 1180 -30 0 1 {name=l202 sig_type=std_logic lab=RD6}
N 1160 -80 1140 -80 {lab=VGND}
C {devices/lab_pin.sym} 1140 -80 0 0 {name=l203 sig_type=std_logic lab=VGND}
C {sky130_fd_pr/res_xhigh_po_0p69.sym} 1300 -80 0 0 {name=RDIV_6
L=34.1
model=res_xhigh_po_0p69
spiceprefix=X
mult=1}
N 1300 -110 1300 -130 {lab=RD6}
C {devices/lab_pin.sym} 1300 -130 0 1 {name=l204 sig_type=std_logic lab=RD6}
N 1300 -50 1300 -30 {lab=RD7}
C {devices/lab_pin.sym} 1300 -30 0 1 {name=l205 sig_type=std_logic lab=RD7}
N 1280 -80 1260 -80 {lab=VGND}
C {devices/lab_pin.sym} 1260 -80 0 0 {name=l206 sig_type=std_logic lab=VGND}
C {sky130_fd_pr/res_xhigh_po_0p69.sym} 1420 -80 0 0 {name=RDIV_7
L=34.1
model=res_xhigh_po_0p69
spiceprefix=X
mult=1}
N 1420 -110 1420 -130 {lab=RD7}
C {devices/lab_pin.sym} 1420 -130 0 1 {name=l207 sig_type=std_logic lab=RD7}
N 1420 -50 1420 -30 {lab=V6}
C {devices/lab_pin.sym} 1420 -30 0 1 {name=l208 sig_type=std_logic lab=V6}
N 1400 -80 1380 -80 {lab=VGND}
C {devices/lab_pin.sym} 1380 -80 0 0 {name=l209 sig_type=std_logic lab=VGND}
C {sky130_fd_pr/res_xhigh_po_2p85.sym} 1780 -80 0 0 {name=RDIVL_0
L=30
model=res_xhigh_po_2p85
spiceprefix=X
mult=1}
N 1780 -110 1780 -130 {lab=V6}
C {devices/lab_pin.sym} 1780 -130 0 1 {name=l216 sig_type=std_logic lab=V6}
N 1780 -50 1780 -30 {lab=RL1}
C {devices/lab_pin.sym} 1780 -30 0 1 {name=l217 sig_type=std_logic lab=RL1}
N 1760 -80 1740 -80 {lab=VGND}
C {devices/lab_pin.sym} 1740 -80 0 0 {name=l218 sig_type=std_logic lab=VGND}
C {sky130_fd_pr/res_xhigh_po_2p85.sym} 1900 -80 0 0 {name=RDIVL_1
L=30
model=res_xhigh_po_2p85
spiceprefix=X
mult=1}
N 1900 -110 1900 -130 {lab=RL1}
C {devices/lab_pin.sym} 1900 -130 0 1 {name=l219 sig_type=std_logic lab=RL1}
N 1900 -50 1900 -30 {lab=RL2}
C {devices/lab_pin.sym} 1900 -30 0 1 {name=l220 sig_type=std_logic lab=RL2}
N 1880 -80 1860 -80 {lab=VGND}
C {devices/lab_pin.sym} 1860 -80 0 0 {name=l221 sig_type=std_logic lab=VGND}
C {sky130_fd_pr/res_xhigh_po_2p85.sym} 2020 -80 0 0 {name=RDIVL_2
L=30
model=res_xhigh_po_2p85
spiceprefix=X
mult=1}
N 2020 -110 2020 -130 {lab=RL2}
C {devices/lab_pin.sym} 2020 -130 0 1 {name=l222 sig_type=std_logic lab=RL2}
N 2020 -50 2020 -30 {lab=RL3}
C {devices/lab_pin.sym} 2020 -30 0 1 {name=l223 sig_type=std_logic lab=RL3}
N 2000 -80 1980 -80 {lab=VGND}
C {devices/lab_pin.sym} 1980 -80 0 0 {name=l224 sig_type=std_logic lab=VGND}
C {sky130_fd_pr/res_xhigh_po_2p85.sym} 2140 -80 0 0 {name=RDIVL_3
L=30
model=res_xhigh_po_2p85
spiceprefix=X
mult=1}
N 2140 -110 2140 -130 {lab=RL3}
C {devices/lab_pin.sym} 2140 -130 0 1 {name=l225 sig_type=std_logic lab=RL3}
N 2140 -50 2140 -30 {lab=V12}
C {devices/lab_pin.sym} 2140 -30 0 1 {name=l226 sig_type=std_logic lab=V12}
N 2120 -80 2100 -80 {lab=VGND}
C {devices/lab_pin.sym} 2100 -80 0 0 {name=l227 sig_type=std_logic lab=VGND}
C {sky130_fd_pr/res_xhigh_po_2p85.sym} 2260 -80 0 0 {name=RDIVL_4
L=30
model=res_xhigh_po_2p85
spiceprefix=X
mult=1}
N 2260 -110 2260 -130 {lab=V12}
C {devices/lab_pin.sym} 2260 -130 0 1 {name=l228 sig_type=std_logic lab=V12}
N 2260 -50 2260 -30 {lab=RL5}
C {devices/lab_pin.sym} 2260 -30 0 1 {name=l229 sig_type=std_logic lab=RL5}
N 2240 -80 2220 -80 {lab=VGND}
C {devices/lab_pin.sym} 2220 -80 0 0 {name=l230 sig_type=std_logic lab=VGND}
C {sky130_fd_pr/res_xhigh_po_2p85.sym} 2380 -80 0 0 {name=RDIVL_5
L=30
model=res_xhigh_po_2p85
spiceprefix=X
mult=1}
N 2380 -110 2380 -130 {lab=RL5}
C {devices/lab_pin.sym} 2380 -130 0 1 {name=l231 sig_type=std_logic lab=RL5}
N 2380 -50 2380 -30 {lab=V24}
C {devices/lab_pin.sym} 2380 -30 0 1 {name=l232 sig_type=std_logic lab=V24}
N 2360 -80 2340 -80 {lab=VGND}
C {devices/lab_pin.sym} 2340 -80 0 0 {name=l233 sig_type=std_logic lab=VGND}
C {sky130_fd_pr/res_xhigh_po_2p85.sym} 2500 -80 0 0 {name=RDIVL_6
L=30
model=res_xhigh_po_2p85
spiceprefix=X
mult=1}
N 2500 -110 2500 -130 {lab=V24}
C {devices/lab_pin.sym} 2500 -130 0 1 {name=l234 sig_type=std_logic lab=V24}
N 2500 -50 2500 -30 {lab=V48}
C {devices/lab_pin.sym} 2500 -30 0 1 {name=l235 sig_type=std_logic lab=V48}
N 2480 -80 2460 -80 {lab=VGND}
C {devices/lab_pin.sym} 2460 -80 0 0 {name=l236 sig_type=std_logic lab=VGND}
C {sky130_fd_pr/res_xhigh_po_2p85.sym} 2620 -80 0 0 {name=RDIVL_7
L=30
model=res_xhigh_po_2p85
spiceprefix=X
mult=1}
N 2620 -110 2620 -130 {lab=V48}
C {devices/lab_pin.sym} 2620 -130 0 1 {name=l237 sig_type=std_logic lab=V48}
N 2620 -50 2620 -30 {lab=VGND}
C {devices/lab_pin.sym} 2620 -30 0 1 {name=l238 sig_type=std_logic lab=VGND}
N 2600 -80 2580 -80 {lab=VGND}
C {devices/lab_pin.sym} 2580 -80 0 0 {name=l239 sig_type=std_logic lab=VGND}
T {MIM capacitors (~2 fF/um2)} 300 380 0 0 0.45 0.45 {}
C {sky130_fd_pr/cap_mim_m3_1.sym} 340 500 0 0 {name=CC0 model=cap_mim_m3_1 W=10 L=10 MF=1 spiceprefix=X}
N 340 470 340 450 {lab=CT0}
C {devices/lab_pin.sym} 340 450 0 1 {name=l240 sig_type=std_logic lab=CT0}
N 340 530 340 550 {lab=VGND}
C {devices/lab_pin.sym} 340 550 0 1 {name=l241 sig_type=std_logic lab=VGND}
C {sky130_fd_pr/cap_mim_m3_1.sym} 500 500 0 0 {name=CC1 model=cap_mim_m3_1 W=10 L=20 MF=1 spiceprefix=X}
N 500 470 500 450 {lab=CT1}
C {devices/lab_pin.sym} 500 450 0 1 {name=l242 sig_type=std_logic lab=CT1}
N 500 530 500 550 {lab=VGND}
C {devices/lab_pin.sym} 500 550 0 1 {name=l243 sig_type=std_logic lab=VGND}
C {sky130_fd_pr/cap_mim_m3_1.sym} 660 500 0 0 {name=CC2 model=cap_mim_m3_1 W=20 L=20 MF=1 spiceprefix=X}
N 660 470 660 450 {lab=CT2}
C {devices/lab_pin.sym} 660 450 0 1 {name=l244 sig_type=std_logic lab=CT2}
N 660 530 660 550 {lab=VGND}
C {devices/lab_pin.sym} 660 550 0 1 {name=l245 sig_type=std_logic lab=VGND}
C {sky130_fd_pr/cap_mim_m3_1.sym} 820 500 0 0 {name=CC3 model=cap_mim_m3_1 W=20 L=20 MF=2 spiceprefix=X}
N 820 470 820 450 {lab=CT3}
C {devices/lab_pin.sym} 820 450 0 1 {name=l246 sig_type=std_logic lab=CT3}
N 820 530 820 550 {lab=VGND}
C {devices/lab_pin.sym} 820 550 0 1 {name=l247 sig_type=std_logic lab=VGND}
C {sky130_fd_pr/cap_mim_m3_1.sym} 980 500 0 0 {name=CC4 model=cap_mim_m3_1 W=20 L=20 MF=4 spiceprefix=X}
N 980 470 980 450 {lab=CT4}
C {devices/lab_pin.sym} 980 450 0 1 {name=l248 sig_type=std_logic lab=CT4}
N 980 530 980 550 {lab=VGND}
C {devices/lab_pin.sym} 980 550 0 1 {name=l249 sig_type=std_logic lab=VGND}
C {sky130_fd_pr/cap_mim_m3_1.sym} 1140 500 0 0 {name=CF0 model=cap_mim_m3_1 W=10 L=10 MF=1 spiceprefix=X}
N 1140 470 1140 450 {lab=FT0}
C {devices/lab_pin.sym} 1140 450 0 1 {name=l250 sig_type=std_logic lab=FT0}
N 1140 530 1140 550 {lab=VGND}
C {devices/lab_pin.sym} 1140 550 0 1 {name=l251 sig_type=std_logic lab=VGND}
C {sky130_fd_pr/cap_mim_m3_1.sym} 1300 500 0 0 {name=CF1 model=cap_mim_m3_1 W=10 L=10 MF=1 spiceprefix=X}
N 1300 470 1300 450 {lab=FT1}
C {devices/lab_pin.sym} 1300 450 0 1 {name=l252 sig_type=std_logic lab=FT1}
N 1300 530 1300 550 {lab=VGND}
C {devices/lab_pin.sym} 1300 550 0 1 {name=l253 sig_type=std_logic lab=VGND}
C {sky130_fd_pr/cap_mim_m3_1.sym} 1460 500 0 0 {name=CF2 model=cap_mim_m3_1 W=10 L=20 MF=1 spiceprefix=X}
N 1460 470 1460 450 {lab=FT2}
C {devices/lab_pin.sym} 1460 450 0 1 {name=l254 sig_type=std_logic lab=FT2}
N 1460 530 1460 550 {lab=VGND}
C {devices/lab_pin.sym} 1460 550 0 1 {name=l255 sig_type=std_logic lab=VGND}
C {sky130_fd_pr/cap_mim_m3_1.sym} 1620 500 0 0 {name=CINT model=cap_mim_m3_1 W=20 L=20 MF=4 spiceprefix=X}
N 1620 470 1620 450 {lab=S}
C {devices/lab_pin.sym} 1620 450 0 1 {name=l256 sig_type=std_logic lab=S}
N 1620 530 1620 550 {lab=OUT}
C {devices/lab_pin.sym} 1620 550 0 1 {name=l257 sig_type=std_logic lab=OUT}
C {sky130_fd_pr/cap_mim_m3_1.sym} 1780 500 0 0 {name=CM model=cap_mim_m3_1 W=20 L=8 MF=1 spiceprefix=X}
N 1780 470 1780 450 {lab=NZ}
C {devices/lab_pin.sym} 1780 450 0 1 {name=l258 sig_type=std_logic lab=NZ}
N 1780 530 1780 550 {lab=OUT}
C {devices/lab_pin.sym} 1780 550 0 1 {name=l259 sig_type=std_logic lab=OUT}
C {sky130_fd_pr/cap_mim_m3_1.sym} 1940 500 0 0 {name=CVT model=cap_mim_m3_1 W=10 L=10 MF=1 spiceprefix=X}
N 1940 470 1940 450 {lab=VCM}
C {devices/lab_pin.sym} 1940 450 0 1 {name=l260 sig_type=std_logic lab=VCM}
N 1940 530 1940 550 {lab=VDPWR}
C {devices/lab_pin.sym} 1940 550 0 1 {name=l261 sig_type=std_logic lab=VDPWR}
C {sky130_fd_pr/cap_mim_m3_1.sym} 2100 500 0 0 {name=CVB model=cap_mim_m3_1 W=20 L=25 MF=1 spiceprefix=X}
N 2100 470 2100 450 {lab=VCM}
C {devices/lab_pin.sym} 2100 450 0 1 {name=l262 sig_type=std_logic lab=VCM}
N 2100 530 2100 550 {lab=VGND}
C {devices/lab_pin.sym} 2100 550 0 1 {name=l263 sig_type=std_logic lab=VGND}
T {Clocks, switch gating, quantizer (sky130_fd_sc_hd)} 300 640 0 0 0.45 0.45 {}
C {sky130_stdcells/inv_1.sym} 420 760 0 0 {name=xen VGND=VGND VNB=VGND VPB=VDPWR VPWR=VDPWR prefix=sky130_fd_sc_hd__ }
N 380 760 360 760 {lab=EN}
C {devices/lab_pin.sym} 360 760 0 0 {name=l264 sig_type=std_logic lab=EN}
N 460 760 480 760 {lab=EN_N}
C {devices/lab_pin.sym} 480 760 0 1 {name=l265 sig_type=std_logic lab=EN_N}
C {sky130_stdcells/and2_1.sym} 760 760 0 0 {name=xcg VGND=VGND VNB=VGND VPB=VDPWR VPWR=VDPWR prefix=sky130_fd_sc_hd__ }
N 700 740 680 740 {lab=CLK}
C {devices/lab_pin.sym} 680 740 0 0 {name=l266 sig_type=std_logic lab=CLK}
N 700 780 680 780 {lab=EN}
C {devices/lab_pin.sym} 680 780 0 0 {name=l267 sig_type=std_logic lab=EN}
N 820 760 840 760 {lab=CLKG}
C {devices/lab_pin.sym} 840 760 0 1 {name=l268 sig_type=std_logic lab=CLKG}
C {sky130_stdcells/inv_1.sym} 1100 760 0 0 {name=xcb VGND=VGND VNB=VGND VPB=VDPWR VPWR=VDPWR prefix=sky130_fd_sc_hd__ }
N 1060 760 1040 760 {lab=CLKG}
C {devices/lab_pin.sym} 1040 760 0 0 {name=l269 sig_type=std_logic lab=CLKG}
N 1140 760 1160 760 {lab=CLKGB}
C {devices/lab_pin.sym} 1160 760 0 1 {name=l270 sig_type=std_logic lab=CLKGB}
C {sky130_stdcells/nor2_1.sym} 1440 760 0 0 {name=xn1 VGND=VGND VNB=VGND VPB=VDPWR VPWR=VDPWR prefix=sky130_fd_sc_hd__ }
N 1380 740 1360 740 {lab=CLKG}
C {devices/lab_pin.sym} 1360 740 0 0 {name=l271 sig_type=std_logic lab=CLKG}
N 1380 780 1360 780 {lab=D2}
C {devices/lab_pin.sym} 1360 780 0 0 {name=l272 sig_type=std_logic lab=D2}
N 1500 760 1520 760 {lab=P1}
C {devices/lab_pin.sym} 1520 760 0 1 {name=l273 sig_type=std_logic lab=P1}
C {sky130_stdcells/nor2_1.sym} 1780 760 0 0 {name=xn2 VGND=VGND VNB=VGND VPB=VDPWR VPWR=VDPWR prefix=sky130_fd_sc_hd__ }
N 1720 740 1700 740 {lab=CLKGB}
C {devices/lab_pin.sym} 1700 740 0 0 {name=l274 sig_type=std_logic lab=CLKGB}
N 1720 780 1700 780 {lab=D1}
C {devices/lab_pin.sym} 1700 780 0 0 {name=l275 sig_type=std_logic lab=D1}
N 1840 760 1860 760 {lab=P2}
C {devices/lab_pin.sym} 1860 760 0 1 {name=l276 sig_type=std_logic lab=P2}
C {sky130_stdcells/clkdlybuf4s50_1.sym} 2120 760 0 0 {name=xd1 VGND=VGND VNB=VGND VPB=VDPWR VPWR=VDPWR prefix=sky130_fd_sc_hd__ }
N 2080 760 2060 760 {lab=P1}
C {devices/lab_pin.sym} 2060 760 0 0 {name=l277 sig_type=std_logic lab=P1}
N 2160 760 2180 760 {lab=D1}
C {devices/lab_pin.sym} 2180 760 0 1 {name=l278 sig_type=std_logic lab=D1}
C {sky130_stdcells/clkdlybuf4s50_1.sym} 2460 760 0 0 {name=xd2 VGND=VGND VNB=VGND VPB=VDPWR VPWR=VDPWR prefix=sky130_fd_sc_hd__ }
N 2420 760 2400 760 {lab=P2}
C {devices/lab_pin.sym} 2400 760 0 0 {name=l279 sig_type=std_logic lab=P2}
N 2500 760 2520 760 {lab=D2}
C {devices/lab_pin.sym} 2520 760 0 1 {name=l280 sig_type=std_logic lab=D2}
C {sky130_stdcells/inv_1.sym} 420 920 0 0 {name=xp1b VGND=VGND VNB=VGND VPB=VDPWR VPWR=VDPWR prefix=sky130_fd_sc_hd__ }
N 380 920 360 920 {lab=P1}
C {devices/lab_pin.sym} 360 920 0 0 {name=l281 sig_type=std_logic lab=P1}
N 460 920 480 920 {lab=P1B}
C {devices/lab_pin.sym} 480 920 0 1 {name=l282 sig_type=std_logic lab=P1B}
C {sky130_stdcells/and2_1.sym} 760 920 0 0 {name=xtc0 VGND=VGND VNB=VGND VPB=VDPWR VPWR=VDPWR prefix=sky130_fd_sc_hd__ }
N 700 900 680 900 {lab=P2}
C {devices/lab_pin.sym} 680 900 0 0 {name=l283 sig_type=std_logic lab=P2}
N 700 940 680 940 {lab=C0}
C {devices/lab_pin.sym} 680 940 0 0 {name=l284 sig_type=std_logic lab=C0}
N 820 920 840 920 {lab=TC0}
C {devices/lab_pin.sym} 840 920 0 1 {name=l285 sig_type=std_logic lab=TC0}
C {sky130_stdcells/and2_1.sym} 1100 920 0 0 {name=xtc1 VGND=VGND VNB=VGND VPB=VDPWR VPWR=VDPWR prefix=sky130_fd_sc_hd__ }
N 1040 900 1020 900 {lab=P2}
C {devices/lab_pin.sym} 1020 900 0 0 {name=l286 sig_type=std_logic lab=P2}
N 1040 940 1020 940 {lab=C1}
C {devices/lab_pin.sym} 1020 940 0 0 {name=l287 sig_type=std_logic lab=C1}
N 1160 920 1180 920 {lab=TC1}
C {devices/lab_pin.sym} 1180 920 0 1 {name=l288 sig_type=std_logic lab=TC1}
C {sky130_stdcells/and2_1.sym} 1440 920 0 0 {name=xtc2 VGND=VGND VNB=VGND VPB=VDPWR VPWR=VDPWR prefix=sky130_fd_sc_hd__ }
N 1380 900 1360 900 {lab=P2}
C {devices/lab_pin.sym} 1360 900 0 0 {name=l289 sig_type=std_logic lab=P2}
N 1380 940 1360 940 {lab=C2}
C {devices/lab_pin.sym} 1360 940 0 0 {name=l290 sig_type=std_logic lab=C2}
N 1500 920 1520 920 {lab=TC2}
C {devices/lab_pin.sym} 1520 920 0 1 {name=l291 sig_type=std_logic lab=TC2}
C {sky130_stdcells/and2_1.sym} 1780 920 0 0 {name=xtc3 VGND=VGND VNB=VGND VPB=VDPWR VPWR=VDPWR prefix=sky130_fd_sc_hd__ }
N 1720 900 1700 900 {lab=P2}
C {devices/lab_pin.sym} 1700 900 0 0 {name=l292 sig_type=std_logic lab=P2}
N 1720 940 1700 940 {lab=C3}
C {devices/lab_pin.sym} 1700 940 0 0 {name=l293 sig_type=std_logic lab=C3}
N 1840 920 1860 920 {lab=TC3}
C {devices/lab_pin.sym} 1860 920 0 1 {name=l294 sig_type=std_logic lab=TC3}
C {sky130_stdcells/and2_1.sym} 2120 920 0 0 {name=xtc4 VGND=VGND VNB=VGND VPB=VDPWR VPWR=VDPWR prefix=sky130_fd_sc_hd__ }
N 2060 900 2040 900 {lab=P2}
C {devices/lab_pin.sym} 2040 900 0 0 {name=l295 sig_type=std_logic lab=P2}
N 2060 940 2040 940 {lab=C4}
C {devices/lab_pin.sym} 2040 940 0 0 {name=l296 sig_type=std_logic lab=C4}
N 2180 920 2200 920 {lab=TC4}
C {devices/lab_pin.sym} 2200 920 0 1 {name=l297 sig_type=std_logic lab=TC4}
C {sky130_stdcells/and2_1.sym} 2460 920 0 0 {name=xtf0 VGND=VGND VNB=VGND VPB=VDPWR VPWR=VDPWR prefix=sky130_fd_sc_hd__ }
N 2400 900 2380 900 {lab=P2}
C {devices/lab_pin.sym} 2380 900 0 0 {name=l298 sig_type=std_logic lab=P2}
N 2400 940 2380 940 {lab=Q}
C {devices/lab_pin.sym} 2380 940 0 0 {name=l299 sig_type=std_logic lab=Q}
N 2520 920 2540 920 {lab=TF0}
C {devices/lab_pin.sym} 2540 920 0 1 {name=l300 sig_type=std_logic lab=TF0}
C {sky130_stdcells/and2_1.sym} 420 1080 0 0 {name=xtf1 VGND=VGND VNB=VGND VPB=VDPWR VPWR=VDPWR prefix=sky130_fd_sc_hd__ }
N 360 1060 340 1060 {lab=TF0}
C {devices/lab_pin.sym} 340 1060 0 0 {name=l301 sig_type=std_logic lab=TF0}
N 360 1100 340 1100 {lab=G0}
C {devices/lab_pin.sym} 340 1100 0 0 {name=l302 sig_type=std_logic lab=G0}
N 480 1080 500 1080 {lab=TF1}
C {devices/lab_pin.sym} 500 1080 0 1 {name=l303 sig_type=std_logic lab=TF1}
C {sky130_stdcells/and2_1.sym} 760 1080 0 0 {name=xtf2 VGND=VGND VNB=VGND VPB=VDPWR VPWR=VDPWR prefix=sky130_fd_sc_hd__ }
N 700 1060 680 1060 {lab=TF0}
C {devices/lab_pin.sym} 680 1060 0 0 {name=l304 sig_type=std_logic lab=TF0}
N 700 1100 680 1100 {lab=G1}
C {devices/lab_pin.sym} 680 1100 0 0 {name=l305 sig_type=std_logic lab=G1}
N 820 1080 840 1080 {lab=TF2}
C {devices/lab_pin.sym} 840 1080 0 1 {name=l306 sig_type=std_logic lab=TF2}
C {sky130_stdcells/inv_1.sym} 1100 1080 0 0 {name=xcmp VGND=VGND VNB=VGND VPB=VDPWR VPWR=VDPWR prefix=sky130_fd_sc_hd__ }
N 1060 1080 1040 1080 {lab=CMPN}
C {devices/lab_pin.sym} 1040 1080 0 0 {name=l307 sig_type=std_logic lab=CMPN}
N 1140 1080 1160 1080 {lab=CMP}
C {devices/lab_pin.sym} 1160 1080 0 1 {name=l308 sig_type=std_logic lab=CMP}
C {sky130_stdcells/dfrtp_1.sym} 1440 1080 0 0 {name=xff VGND=VGND VNB=VGND VPB=VDPWR VPWR=VDPWR prefix=sky130_fd_sc_hd__ }
N 1350 1060 1330 1060 {lab=CLKGB}
C {devices/lab_pin.sym} 1330 1060 0 0 {name=l309 sig_type=std_logic lab=CLKGB}
N 1350 1080 1330 1080 {lab=CMP}
C {devices/lab_pin.sym} 1330 1080 0 0 {name=l310 sig_type=std_logic lab=CMP}
N 1350 1100 1330 1100 {lab=EN}
C {devices/lab_pin.sym} 1330 1100 0 0 {name=l311 sig_type=std_logic lab=EN}
N 1530 1060 1550 1060 {lab=Q}
C {devices/lab_pin.sym} 1550 1060 0 1 {name=l312 sig_type=std_logic lab=Q}
C {sky130_stdcells/buf_2.sym} 1780 1080 0 0 {name=xob VGND=VGND VNB=VGND VPB=VDPWR VPWR=VDPWR prefix=sky130_fd_sc_hd__ }
N 1740 1080 1720 1080 {lab=Q}
C {devices/lab_pin.sym} 1720 1080 0 0 {name=l313 sig_type=std_logic lab=Q}
N 1820 1080 1840 1080 {lab=BIT}
C {devices/lab_pin.sym} 1840 1080 0 1 {name=l314 sig_type=std_logic lab=BIT}
C {sky130_stdcells/inv_1.sym} 2120 1080 0 0 {name=xr0n VGND=VGND VNB=VGND VPB=VDPWR VPWR=VDPWR prefix=sky130_fd_sc_hd__ }
N 2080 1080 2060 1080 {lab=R0}
C {devices/lab_pin.sym} 2060 1080 0 0 {name=l315 sig_type=std_logic lab=R0}
N 2160 1080 2180 1080 {lab=R0N}
C {devices/lab_pin.sym} 2180 1080 0 1 {name=l316 sig_type=std_logic lab=R0N}
C {sky130_stdcells/inv_1.sym} 2460 1080 0 0 {name=xr1n VGND=VGND VNB=VGND VPB=VDPWR VPWR=VDPWR prefix=sky130_fd_sc_hd__ }
N 2420 1080 2400 1080 {lab=R1}
C {devices/lab_pin.sym} 2400 1080 0 0 {name=l317 sig_type=std_logic lab=R1}
N 2500 1080 2520 1080 {lab=R1N}
C {devices/lab_pin.sym} 2520 1080 0 1 {name=l318 sig_type=std_logic lab=R1N}
C {sky130_stdcells/nor2_1.sym} 420 1240 0 0 {name=xsl0 VGND=VGND VNB=VGND VPB=VDPWR VPWR=VDPWR prefix=sky130_fd_sc_hd__ }
N 360 1220 340 1220 {lab=R0}
C {devices/lab_pin.sym} 340 1220 0 0 {name=l319 sig_type=std_logic lab=R0}
N 360 1260 340 1260 {lab=R1}
C {devices/lab_pin.sym} 340 1260 0 0 {name=l320 sig_type=std_logic lab=R1}
N 480 1240 500 1240 {lab=SL0}
C {devices/lab_pin.sym} 500 1240 0 1 {name=l321 sig_type=std_logic lab=SL0}
C {sky130_stdcells/nor2_1.sym} 760 1240 0 0 {name=xsl1 VGND=VGND VNB=VGND VPB=VDPWR VPWR=VDPWR prefix=sky130_fd_sc_hd__ }
N 700 1220 680 1220 {lab=R0N}
C {devices/lab_pin.sym} 680 1220 0 0 {name=l322 sig_type=std_logic lab=R0N}
N 700 1260 680 1260 {lab=R1}
C {devices/lab_pin.sym} 680 1260 0 0 {name=l323 sig_type=std_logic lab=R1}
N 820 1240 840 1240 {lab=SL1}
C {devices/lab_pin.sym} 840 1240 0 1 {name=l324 sig_type=std_logic lab=SL1}
C {sky130_stdcells/nor2_1.sym} 1100 1240 0 0 {name=xsl2 VGND=VGND VNB=VGND VPB=VDPWR VPWR=VDPWR prefix=sky130_fd_sc_hd__ }
N 1040 1220 1020 1220 {lab=R0}
C {devices/lab_pin.sym} 1020 1220 0 0 {name=l325 sig_type=std_logic lab=R0}
N 1040 1260 1020 1260 {lab=R1N}
C {devices/lab_pin.sym} 1020 1260 0 0 {name=l326 sig_type=std_logic lab=R1N}
N 1160 1240 1180 1240 {lab=SL2}
C {devices/lab_pin.sym} 1180 1240 0 1 {name=l327 sig_type=std_logic lab=SL2}
C {sky130_stdcells/and2_1.sym} 1440 1240 0 0 {name=xsl3 VGND=VGND VNB=VGND VPB=VDPWR VPWR=VDPWR prefix=sky130_fd_sc_hd__ }
N 1380 1220 1360 1220 {lab=R0}
C {devices/lab_pin.sym} 1360 1220 0 0 {name=l328 sig_type=std_logic lab=R0}
N 1380 1260 1360 1260 {lab=R1}
C {devices/lab_pin.sym} 1360 1260 0 0 {name=l329 sig_type=std_logic lab=R1}
N 1500 1240 1520 1240 {lab=SL3}
C {devices/lab_pin.sym} 1520 1240 0 1 {name=l330 sig_type=std_logic lab=SL3}
T {OTA chopper: CH toggles at every P1 rising edge (phase 1, after the comparator decision).
CH = 0: S -> MP1, VCM -> MP2 (gates GP1, GP2), diode MN3, output N2.  CH = 1: S -> MP2, VCM -> MP1, diode MN4, output N1.
The OTA offset and 1/f noise alternate in sign between cycles and cancel in the charge balance.} 260 -460 0 0 0.35 0.35 {}
C {sky130_fd_pr/nfet_01v8.sym} 300 -340 0 0 {name=MCHA1
W=0.84
L=0.15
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
N 320 -370 320 -390 {lab=S}
C {devices/lab_pin.sym} 320 -390 0 1 {name=l331 sig_type=std_logic lab=S}
N 320 -310 320 -290 {lab=GP1}
C {devices/lab_pin.sym} 320 -290 0 1 {name=l332 sig_type=std_logic lab=GP1}
N 280 -340 260 -340 {lab=CHB}
C {devices/lab_pin.sym} 260 -340 0 0 {name=l333 sig_type=std_logic lab=CHB}
N 320 -340 340 -340 {lab=VGND}
C {devices/lab_pin.sym} 340 -340 0 1 {name=l334 sig_type=std_logic lab=VGND}
C {sky130_fd_pr/nfet_01v8.sym} 520 -340 0 0 {name=MCHB1
W=0.84
L=0.15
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
N 540 -370 540 -390 {lab=VCM}
C {devices/lab_pin.sym} 540 -390 0 1 {name=l335 sig_type=std_logic lab=VCM}
N 540 -310 540 -290 {lab=GP1}
C {devices/lab_pin.sym} 540 -290 0 1 {name=l336 sig_type=std_logic lab=GP1}
N 500 -340 480 -340 {lab=CH}
C {devices/lab_pin.sym} 480 -340 0 0 {name=l337 sig_type=std_logic lab=CH}
N 540 -340 560 -340 {lab=VGND}
C {devices/lab_pin.sym} 560 -340 0 1 {name=l338 sig_type=std_logic lab=VGND}
C {sky130_fd_pr/nfet_01v8.sym} 740 -340 0 0 {name=MCHA2
W=0.84
L=0.15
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
N 760 -370 760 -390 {lab=VCM}
C {devices/lab_pin.sym} 760 -390 0 1 {name=l339 sig_type=std_logic lab=VCM}
N 760 -310 760 -290 {lab=GP2}
C {devices/lab_pin.sym} 760 -290 0 1 {name=l340 sig_type=std_logic lab=GP2}
N 720 -340 700 -340 {lab=CHB}
C {devices/lab_pin.sym} 700 -340 0 0 {name=l341 sig_type=std_logic lab=CHB}
N 760 -340 780 -340 {lab=VGND}
C {devices/lab_pin.sym} 780 -340 0 1 {name=l342 sig_type=std_logic lab=VGND}
C {sky130_fd_pr/nfet_01v8.sym} 960 -340 0 0 {name=MCHB2
W=0.84
L=0.15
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
N 980 -370 980 -390 {lab=S}
C {devices/lab_pin.sym} 980 -390 0 1 {name=l343 sig_type=std_logic lab=S}
N 980 -310 980 -290 {lab=GP2}
C {devices/lab_pin.sym} 980 -290 0 1 {name=l344 sig_type=std_logic lab=GP2}
N 940 -340 920 -340 {lab=CH}
C {devices/lab_pin.sym} 920 -340 0 0 {name=l345 sig_type=std_logic lab=CH}
N 980 -340 1000 -340 {lab=VGND}
C {devices/lab_pin.sym} 1000 -340 0 1 {name=l346 sig_type=std_logic lab=VGND}
C {sky130_fd_pr/nfet_01v8.sym} 1180 -340 0 0 {name=MCHAM
W=0.84
L=0.15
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
N 1200 -370 1200 -390 {lab=N1}
C {devices/lab_pin.sym} 1200 -390 0 1 {name=l347 sig_type=std_logic lab=N1}
N 1200 -310 1200 -290 {lab=NG}
C {devices/lab_pin.sym} 1200 -290 0 1 {name=l348 sig_type=std_logic lab=NG}
N 1160 -340 1140 -340 {lab=CHB}
C {devices/lab_pin.sym} 1140 -340 0 0 {name=l349 sig_type=std_logic lab=CHB}
N 1200 -340 1220 -340 {lab=VGND}
C {devices/lab_pin.sym} 1220 -340 0 1 {name=l350 sig_type=std_logic lab=VGND}
C {sky130_fd_pr/nfet_01v8.sym} 1400 -340 0 0 {name=MCHBM
W=0.84
L=0.15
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
N 1420 -370 1420 -390 {lab=N2}
C {devices/lab_pin.sym} 1420 -390 0 1 {name=l351 sig_type=std_logic lab=N2}
N 1420 -310 1420 -290 {lab=NG}
C {devices/lab_pin.sym} 1420 -290 0 1 {name=l352 sig_type=std_logic lab=NG}
N 1380 -340 1360 -340 {lab=CH}
C {devices/lab_pin.sym} 1360 -340 0 0 {name=l353 sig_type=std_logic lab=CH}
N 1420 -340 1440 -340 {lab=VGND}
C {devices/lab_pin.sym} 1440 -340 0 1 {name=l354 sig_type=std_logic lab=VGND}
C {sky130_fd_pr/nfet_01v8.sym} 1620 -340 0 0 {name=MCHAO
W=0.84
L=0.15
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
N 1640 -370 1640 -390 {lab=N2}
C {devices/lab_pin.sym} 1640 -390 0 1 {name=l355 sig_type=std_logic lab=N2}
N 1640 -310 1640 -290 {lab=N2X}
C {devices/lab_pin.sym} 1640 -290 0 1 {name=l356 sig_type=std_logic lab=N2X}
N 1600 -340 1580 -340 {lab=CHB}
C {devices/lab_pin.sym} 1580 -340 0 0 {name=l357 sig_type=std_logic lab=CHB}
N 1640 -340 1660 -340 {lab=VGND}
C {devices/lab_pin.sym} 1660 -340 0 1 {name=l358 sig_type=std_logic lab=VGND}
C {sky130_fd_pr/nfet_01v8.sym} 1840 -340 0 0 {name=MCHBO
W=0.84
L=0.15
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
N 1860 -370 1860 -390 {lab=N1}
C {devices/lab_pin.sym} 1860 -390 0 1 {name=l359 sig_type=std_logic lab=N1}
N 1860 -310 1860 -290 {lab=N2X}
C {devices/lab_pin.sym} 1860 -290 0 1 {name=l360 sig_type=std_logic lab=N2X}
N 1820 -340 1800 -340 {lab=CH}
C {devices/lab_pin.sym} 1800 -340 0 0 {name=l361 sig_type=std_logic lab=CH}
N 1860 -340 1880 -340 {lab=VGND}
C {devices/lab_pin.sym} 1880 -340 0 1 {name=l362 sig_type=std_logic lab=VGND}
C {sky130_stdcells/dfrtp_1.sym} 1780 1240 0 0 {name=xch VGND=VGND VNB=VGND VPB=VDPWR VPWR=VDPWR prefix=sky130_fd_sc_hd__ }
N 1690 1220 1670 1220 {lab=P1}
C {devices/lab_pin.sym} 1670 1220 0 0 {name=l363 sig_type=std_logic lab=P1}
N 1690 1240 1670 1240 {lab=CHB}
C {devices/lab_pin.sym} 1670 1240 0 0 {name=l364 sig_type=std_logic lab=CHB}
N 1690 1260 1670 1260 {lab=EN}
C {devices/lab_pin.sym} 1670 1260 0 0 {name=l365 sig_type=std_logic lab=EN}
N 1870 1220 1890 1220 {lab=CH}
C {devices/lab_pin.sym} 1890 1220 0 1 {name=l366 sig_type=std_logic lab=CH}
C {sky130_stdcells/inv_1.sym} 2120 1240 0 0 {name=xchb VGND=VGND VNB=VGND VPB=VDPWR VPWR=VDPWR prefix=sky130_fd_sc_hd__ }
N 2080 1240 2060 1240 {lab=CH}
C {devices/lab_pin.sym} 2060 1240 0 0 {name=l367 sig_type=std_logic lab=CH}
N 2160 1240 2180 1240 {lab=CHB}
C {devices/lab_pin.sym} 2180 1240 0 1 {name=l368 sig_type=std_logic lab=CHB}
C {devices/title.sym} 160 1460 0 0 {name=l0 author="Mikro Design"}
C {sky130_fd_pr/res_xhigh_po_0p35.sym} 340 80 0 0 {name=RREF_2
L=10
model=res_xhigh_po_0p35
spiceprefix=X
mult=1}
N 340 50 340 30 {lab=RR2}
C {devices/lab_pin.sym} 340 30 0 1 {name=l369 sig_type=std_logic lab=RR2}
N 340 110 340 130 {lab=RR3}
C {devices/lab_pin.sym} 340 130 0 1 {name=l370 sig_type=std_logic lab=RR3}
N 320 80 300 80 {lab=VGND}
C {devices/lab_pin.sym} 300 80 0 0 {name=l371 sig_type=std_logic lab=VGND}
C {sky130_fd_pr/res_xhigh_po_0p35.sym} 460 80 0 0 {name=RREF_3
L=10
model=res_xhigh_po_0p35
spiceprefix=X
mult=1}
N 460 50 460 30 {lab=RR3}
C {devices/lab_pin.sym} 460 30 0 1 {name=l372 sig_type=std_logic lab=RR3}
N 460 110 460 130 {lab=RR4}
C {devices/lab_pin.sym} 460 130 0 1 {name=l373 sig_type=std_logic lab=RR4}
N 440 80 420 80 {lab=VGND}
C {devices/lab_pin.sym} 420 80 0 0 {name=l374 sig_type=std_logic lab=VGND}
C {sky130_fd_pr/res_xhigh_po_0p35.sym} 580 80 0 0 {name=RREF_4
L=10
model=res_xhigh_po_0p35
spiceprefix=X
mult=1}
N 580 50 580 30 {lab=RR4}
C {devices/lab_pin.sym} 580 30 0 1 {name=l375 sig_type=std_logic lab=RR4}
N 580 110 580 130 {lab=RR5}
C {devices/lab_pin.sym} 580 130 0 1 {name=l376 sig_type=std_logic lab=RR5}
N 560 80 540 80 {lab=VGND}
C {devices/lab_pin.sym} 540 80 0 0 {name=l377 sig_type=std_logic lab=VGND}
C {sky130_fd_pr/res_xhigh_po_0p35.sym} 700 80 0 0 {name=RREF_5
L=10
model=res_xhigh_po_0p35
spiceprefix=X
mult=1}
N 700 50 700 30 {lab=RR5}
C {devices/lab_pin.sym} 700 30 0 1 {name=l378 sig_type=std_logic lab=RR5}
N 700 110 700 130 {lab=RR6}
C {devices/lab_pin.sym} 700 130 0 1 {name=l379 sig_type=std_logic lab=RR6}
N 680 80 660 80 {lab=VGND}
C {devices/lab_pin.sym} 660 80 0 0 {name=l380 sig_type=std_logic lab=VGND}
C {sky130_fd_pr/res_xhigh_po_0p35.sym} 820 80 0 0 {name=RREF_6
L=10
model=res_xhigh_po_0p35
spiceprefix=X
mult=1}
N 820 50 820 30 {lab=RR6}
C {devices/lab_pin.sym} 820 30 0 1 {name=l381 sig_type=std_logic lab=RR6}
N 820 110 820 130 {lab=RR7}
C {devices/lab_pin.sym} 820 130 0 1 {name=l382 sig_type=std_logic lab=RR7}
N 800 80 780 80 {lab=VGND}
C {devices/lab_pin.sym} 780 80 0 0 {name=l383 sig_type=std_logic lab=VGND}
C {sky130_fd_pr/res_xhigh_po_0p35.sym} 940 80 0 0 {name=RREF_7
L=10
model=res_xhigh_po_0p35
spiceprefix=X
mult=1}
N 940 50 940 30 {lab=RR7}
C {devices/lab_pin.sym} 940 30 0 1 {name=l384 sig_type=std_logic lab=RR7}
N 940 110 940 130 {lab=RR8}
C {devices/lab_pin.sym} 940 130 0 1 {name=l385 sig_type=std_logic lab=RR8}
N 920 80 900 80 {lab=VGND}
C {devices/lab_pin.sym} 900 80 0 0 {name=l386 sig_type=std_logic lab=VGND}
C {sky130_fd_pr/res_xhigh_po_0p35.sym} 1060 80 0 0 {name=RREF_8
L=10
model=res_xhigh_po_0p35
spiceprefix=X
mult=1}
N 1060 50 1060 30 {lab=RR8}
C {devices/lab_pin.sym} 1060 30 0 1 {name=l387 sig_type=std_logic lab=RR8}
N 1060 110 1060 130 {lab=RR9}
C {devices/lab_pin.sym} 1060 130 0 1 {name=l388 sig_type=std_logic lab=RR9}
N 1040 80 1020 80 {lab=VGND}
C {devices/lab_pin.sym} 1020 80 0 0 {name=l389 sig_type=std_logic lab=VGND}
C {sky130_fd_pr/res_xhigh_po_0p35.sym} 1180 80 0 0 {name=RREF_9
L=10
model=res_xhigh_po_0p35
spiceprefix=X
mult=1}
N 1180 50 1180 30 {lab=RR9}
C {devices/lab_pin.sym} 1180 30 0 1 {name=l390 sig_type=std_logic lab=RR9}
N 1180 110 1180 130 {lab=RR10}
C {devices/lab_pin.sym} 1180 130 0 1 {name=l391 sig_type=std_logic lab=RR10}
N 1160 80 1140 80 {lab=VGND}
C {devices/lab_pin.sym} 1140 80 0 0 {name=l392 sig_type=std_logic lab=VGND}
C {sky130_fd_pr/res_xhigh_po_0p35.sym} 1300 80 0 0 {name=RREF_10
L=10
model=res_xhigh_po_0p35
spiceprefix=X
mult=1}
N 1300 50 1300 30 {lab=RR10}
C {devices/lab_pin.sym} 1300 30 0 1 {name=l393 sig_type=std_logic lab=RR10}
N 1300 110 1300 130 {lab=RR11}
C {devices/lab_pin.sym} 1300 130 0 1 {name=l394 sig_type=std_logic lab=RR11}
N 1280 80 1260 80 {lab=VGND}
C {devices/lab_pin.sym} 1260 80 0 0 {name=l395 sig_type=std_logic lab=VGND}
C {sky130_fd_pr/res_xhigh_po_0p35.sym} 1420 80 0 0 {name=RREF_11
L=10
model=res_xhigh_po_0p35
spiceprefix=X
mult=1}
N 1420 50 1420 30 {lab=RR11}
C {devices/lab_pin.sym} 1420 30 0 1 {name=l396 sig_type=std_logic lab=RR11}
N 1420 110 1420 130 {lab=RR12}
C {devices/lab_pin.sym} 1420 130 0 1 {name=l397 sig_type=std_logic lab=RR12}
N 1400 80 1380 80 {lab=VGND}
C {devices/lab_pin.sym} 1380 80 0 0 {name=l398 sig_type=std_logic lab=VGND}
C {sky130_fd_pr/res_xhigh_po_0p35.sym} 1540 80 0 0 {name=RREF_12
L=10
model=res_xhigh_po_0p35
spiceprefix=X
mult=1}
N 1540 50 1540 30 {lab=RR12}
C {devices/lab_pin.sym} 1540 30 0 1 {name=l399 sig_type=std_logic lab=RR12}
N 1540 110 1540 130 {lab=RR13}
C {devices/lab_pin.sym} 1540 130 0 1 {name=l400 sig_type=std_logic lab=RR13}
N 1520 80 1500 80 {lab=VGND}
C {devices/lab_pin.sym} 1500 80 0 0 {name=l401 sig_type=std_logic lab=VGND}
C {sky130_fd_pr/res_xhigh_po_0p35.sym} 340 240 0 0 {name=RREF_13
L=10
model=res_xhigh_po_0p35
spiceprefix=X
mult=1}
N 340 210 340 190 {lab=RR13}
C {devices/lab_pin.sym} 340 190 0 1 {name=l402 sig_type=std_logic lab=RR13}
N 340 270 340 290 {lab=RR14}
C {devices/lab_pin.sym} 340 290 0 1 {name=l403 sig_type=std_logic lab=RR14}
N 320 240 300 240 {lab=VGND}
C {devices/lab_pin.sym} 300 240 0 0 {name=l404 sig_type=std_logic lab=VGND}
C {sky130_fd_pr/res_xhigh_po_0p35.sym} 460 240 0 0 {name=RREF_14
L=10
model=res_xhigh_po_0p35
spiceprefix=X
mult=1}
N 460 210 460 190 {lab=RR14}
C {devices/lab_pin.sym} 460 190 0 1 {name=l405 sig_type=std_logic lab=RR14}
N 460 270 460 290 {lab=RR15}
C {devices/lab_pin.sym} 460 290 0 1 {name=l406 sig_type=std_logic lab=RR15}
N 440 240 420 240 {lab=VGND}
C {devices/lab_pin.sym} 420 240 0 0 {name=l407 sig_type=std_logic lab=VGND}
C {sky130_fd_pr/res_xhigh_po_0p35.sym} 580 240 0 0 {name=RREF_15
L=10
model=res_xhigh_po_0p35
spiceprefix=X
mult=1}
N 580 210 580 190 {lab=RR15}
C {devices/lab_pin.sym} 580 190 0 1 {name=l408 sig_type=std_logic lab=RR15}
N 580 270 580 290 {lab=RR16}
C {devices/lab_pin.sym} 580 290 0 1 {name=l409 sig_type=std_logic lab=RR16}
N 560 240 540 240 {lab=VGND}
C {devices/lab_pin.sym} 540 240 0 0 {name=l410 sig_type=std_logic lab=VGND}
C {sky130_fd_pr/res_xhigh_po_0p35.sym} 700 240 0 0 {name=RREF_16
L=10
model=res_xhigh_po_0p35
spiceprefix=X
mult=1}
N 700 210 700 190 {lab=RR16}
C {devices/lab_pin.sym} 700 190 0 1 {name=l411 sig_type=std_logic lab=RR16}
N 700 270 700 290 {lab=RR17}
C {devices/lab_pin.sym} 700 290 0 1 {name=l412 sig_type=std_logic lab=RR17}
N 680 240 660 240 {lab=VGND}
C {devices/lab_pin.sym} 660 240 0 0 {name=l413 sig_type=std_logic lab=VGND}
C {sky130_fd_pr/res_xhigh_po_0p35.sym} 820 240 0 0 {name=RREF_17
L=10
model=res_xhigh_po_0p35
spiceprefix=X
mult=1}
N 820 210 820 190 {lab=RR17}
C {devices/lab_pin.sym} 820 190 0 1 {name=l414 sig_type=std_logic lab=RR17}
N 820 270 820 290 {lab=RR18}
C {devices/lab_pin.sym} 820 290 0 1 {name=l415 sig_type=std_logic lab=RR18}
N 800 240 780 240 {lab=VGND}
C {devices/lab_pin.sym} 780 240 0 0 {name=l416 sig_type=std_logic lab=VGND}
C {sky130_fd_pr/res_xhigh_po_0p35.sym} 940 240 0 0 {name=RREF_18
L=10
model=res_xhigh_po_0p35
spiceprefix=X
mult=1}
N 940 210 940 190 {lab=RR18}
C {devices/lab_pin.sym} 940 190 0 1 {name=l417 sig_type=std_logic lab=RR18}
N 940 270 940 290 {lab=RR19}
C {devices/lab_pin.sym} 940 290 0 1 {name=l418 sig_type=std_logic lab=RR19}
N 920 240 900 240 {lab=VGND}
C {devices/lab_pin.sym} 900 240 0 0 {name=l419 sig_type=std_logic lab=VGND}
C {sky130_fd_pr/res_xhigh_po_0p35.sym} 1060 240 0 0 {name=RREF_19
L=10
model=res_xhigh_po_0p35
spiceprefix=X
mult=1}
N 1060 210 1060 190 {lab=RR19}
C {devices/lab_pin.sym} 1060 190 0 1 {name=l420 sig_type=std_logic lab=RR19}
N 1060 270 1060 290 {lab=RR20}
C {devices/lab_pin.sym} 1060 290 0 1 {name=l421 sig_type=std_logic lab=RR20}
N 1040 240 1020 240 {lab=VGND}
C {devices/lab_pin.sym} 1020 240 0 0 {name=l422 sig_type=std_logic lab=VGND}
C {sky130_fd_pr/res_xhigh_po_0p35.sym} 1180 240 0 0 {name=RREF_20
L=10
model=res_xhigh_po_0p35
spiceprefix=X
mult=1}
N 1180 210 1180 190 {lab=RR20}
C {devices/lab_pin.sym} 1180 190 0 1 {name=l423 sig_type=std_logic lab=RR20}
N 1180 270 1180 290 {lab=RR21}
C {devices/lab_pin.sym} 1180 290 0 1 {name=l424 sig_type=std_logic lab=RR21}
N 1160 240 1140 240 {lab=VGND}
C {devices/lab_pin.sym} 1140 240 0 0 {name=l425 sig_type=std_logic lab=VGND}
C {sky130_fd_pr/res_xhigh_po_0p35.sym} 1300 240 0 0 {name=RREF_21
L=10
model=res_xhigh_po_0p35
spiceprefix=X
mult=1}
N 1300 210 1300 190 {lab=RR21}
C {devices/lab_pin.sym} 1300 190 0 1 {name=l426 sig_type=std_logic lab=RR21}
N 1300 270 1300 290 {lab=RR22}
C {devices/lab_pin.sym} 1300 290 0 1 {name=l427 sig_type=std_logic lab=RR22}
N 1280 240 1260 240 {lab=VGND}
C {devices/lab_pin.sym} 1260 240 0 0 {name=l428 sig_type=std_logic lab=VGND}
C {sky130_fd_pr/res_xhigh_po_0p35.sym} 1420 240 0 0 {name=RREF_22
L=10
model=res_xhigh_po_0p35
spiceprefix=X
mult=1}
N 1420 210 1420 190 {lab=RR22}
C {devices/lab_pin.sym} 1420 190 0 1 {name=l429 sig_type=std_logic lab=RR22}
N 1420 270 1420 290 {lab=RR23}
C {devices/lab_pin.sym} 1420 290 0 1 {name=l430 sig_type=std_logic lab=RR23}
N 1400 240 1380 240 {lab=VGND}
C {devices/lab_pin.sym} 1380 240 0 0 {name=l431 sig_type=std_logic lab=VGND}
C {sky130_fd_pr/res_xhigh_po_0p35.sym} 1540 240 0 0 {name=RREF_23
L=10
model=res_xhigh_po_0p35
spiceprefix=X
mult=1}
N 1540 210 1540 190 {lab=RR23}
C {devices/lab_pin.sym} 1540 190 0 1 {name=l432 sig_type=std_logic lab=RR23}
N 1540 270 1540 290 {lab=NB}
C {devices/lab_pin.sym} 1540 290 0 1 {name=l433 sig_type=std_logic lab=NB}
N 1520 240 1500 240 {lab=VGND}
C {devices/lab_pin.sym} 1500 240 0 0 {name=l434 sig_type=std_logic lab=VGND}
T {Miller capacitor split: CM (20 x 8) always; CMB (20 x 15) in parallel only at RANGE 0/1.
RANGE[1] = 1 (RANGE 2/3): MNCM opens and CMB floats on OUT (no load); the OTA is about
3x faster for the large electrodes of the wide settings.} 2780 -460 0 0 0.35 0.35 {}
C {sky130_fd_pr/cap_mim_m3_1.sym} 2820 -300 0 0 {name=CMB model=cap_mim_m3_1 W=20 L=15 MF=1 spiceprefix=X}
N 2820 -330 2820 -350 {lab=CMB}
C {devices/lab_pin.sym} 2820 -350 0 1 {name=l1000 sig_type=std_logic lab=CMB}
N 2820 -270 2820 -250 {lab=OUT}
C {devices/lab_pin.sym} 2820 -250 0 1 {name=l1001 sig_type=std_logic lab=OUT}
C {sky130_fd_pr/nfet_01v8.sym} 3000 -300 0 0 {name=MNCM
W=0.84
L=0.15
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
N 3020 -330 3020 -350 {lab=NZ}
C {devices/lab_pin.sym} 3020 -350 0 1 {name=l1002 sig_type=std_logic lab=NZ}
N 3020 -270 3020 -250 {lab=CMB}
C {devices/lab_pin.sym} 3020 -250 0 1 {name=l1003 sig_type=std_logic lab=CMB}
N 2980 -300 2960 -300 {lab=R1N}
C {devices/lab_pin.sym} 2960 -300 0 0 {name=l1004 sig_type=std_logic lab=R1N}
N 3020 -300 3040 -300 {lab=VGND}
C {devices/lab_pin.sym} 3040 -300 0 1 {name=l1005 sig_type=std_logic lab=VGND}
T {RANGE 2/3 boost (RANGE[1] = 1, R1N low): MS5 / MS7 connect the sources of MP5B / MP7B
to VDPWR, adding half again to the input pair's tail and to the pull-up of OUT (about +2.7 uA).
With electrodes above about 50 pF the OTA otherwise slews and settles too slowly in the 2 us
of phi2 at 250 kHz (2nd harmonic -65 dBc after layout).} 2780 -160 0 0 0.35 0.35 {}
C {sky130_fd_pr/pfet_01v8.sym} 2820 40 0 0 {name=MP5B
W=4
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
N 2840 10 2840 -10 {lab=P5S}
C {devices/lab_pin.sym} 2840 -10 0 1 {name=l2000 sig_type=std_logic lab=P5S}
N 2840 70 2840 90 {lab=TAIL}
C {devices/lab_pin.sym} 2840 90 0 1 {name=l2001 sig_type=std_logic lab=TAIL}
N 2800 40 2780 40 {lab=PB}
C {devices/lab_pin.sym} 2780 40 0 0 {name=l2002 sig_type=std_logic lab=PB}
N 2840 40 2860 40 {lab=VDPWR}
C {devices/lab_pin.sym} 2860 40 0 1 {name=l2003 sig_type=std_logic lab=VDPWR}
C {sky130_fd_pr/pfet_01v8.sym} 3080 40 0 0 {name=MS5
W=1
L=0.15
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
N 3100 10 3100 -10 {lab=VDPWR}
C {devices/lab_pin.sym} 3100 -10 0 1 {name=l2004 sig_type=std_logic lab=VDPWR}
N 3100 70 3100 90 {lab=P5S}
C {devices/lab_pin.sym} 3100 90 0 1 {name=l2005 sig_type=std_logic lab=P5S}
N 3060 40 3040 40 {lab=R1N}
C {devices/lab_pin.sym} 3040 40 0 0 {name=l2006 sig_type=std_logic lab=R1N}
N 3100 40 3120 40 {lab=VDPWR}
C {devices/lab_pin.sym} 3120 40 0 1 {name=l2007 sig_type=std_logic lab=VDPWR}
C {sky130_fd_pr/pfet_01v8.sym} 3340 40 0 0 {name=MP7B
W=4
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
N 3360 10 3360 -10 {lab=P7S}
C {devices/lab_pin.sym} 3360 -10 0 1 {name=l2008 sig_type=std_logic lab=P7S}
N 3360 70 3360 90 {lab=OUT}
C {devices/lab_pin.sym} 3360 90 0 1 {name=l2009 sig_type=std_logic lab=OUT}
N 3320 40 3300 40 {lab=PB}
C {devices/lab_pin.sym} 3300 40 0 0 {name=l2010 sig_type=std_logic lab=PB}
N 3360 40 3380 40 {lab=VDPWR}
C {devices/lab_pin.sym} 3380 40 0 1 {name=l2011 sig_type=std_logic lab=VDPWR}
C {sky130_fd_pr/pfet_01v8.sym} 3600 40 0 0 {name=MS7
W=1
L=0.15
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
N 3620 10 3620 -10 {lab=VDPWR}
C {devices/lab_pin.sym} 3620 -10 0 1 {name=l2012 sig_type=std_logic lab=VDPWR}
N 3620 70 3620 90 {lab=P7S}
C {devices/lab_pin.sym} 3620 90 0 1 {name=l2013 sig_type=std_logic lab=P7S}
N 3580 40 3560 40 {lab=R1N}
C {devices/lab_pin.sym} 3560 40 0 0 {name=l2014 sig_type=std_logic lab=R1N}
N 3620 40 3640 40 {lab=VDPWR}
C {devices/lab_pin.sym} 3640 40 0 1 {name=l2015 sig_type=std_logic lab=VDPWR}
