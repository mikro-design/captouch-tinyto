v {xschem version=3.4.8RC file_version=1.2}
G {}
K {}
V {}
S {}
E {}
T {captouch_sdm: self-capacitance sigma-delta modulator (charge balance, 1st order)} -200 -1420 0 0 0.7 0.7 {}
T {phi1 (P1): electrode X -> VGND, CC/CF tops -> VDPWR.   phi2 (P2): X -> S, selected CC -> S, CF -> S when BIT = 1.
The OTA (chopped) holds S at VCM and integrates the net charge on CINT; the comparator + DFF give BIT.
RANGE[1:0] puts VCM on one divider tap: VDPWR / 6, 12, 24 or 48 (N), i.e. full scale x 1, 2.2, 4.6, 9.4.
Charge balance: density(BIT) = (Cx * VCM - CC * (VDPWR - VCM)) / (CF * (VDPWR - VCM)) = (Cx/pF * 5/(N-1) - COMP) / (GAIN + 1)
with CC = COMP * 0.2 pF, CF = (GAIN + 1) * 0.2 pF. Independent of VDPWR, temperature and clock rate.} -200 -1350 0 0 0.4 0.4 {}
T {Electrode switches and capacitor DAC} 0 -730 0 0 0.55 0.55 {}
T {phi1: X discharged to VGND, CC/CF tops precharged to VDPWR.  phi2: X -> S; selected CC (C[4:0]) and, when BIT = 1, CF (GAIN) -> S.} 0 -685 0 0 0.32 0.32 {}
T {OTA: chopped two-stage, Miller compensated; integrator CINT; comparator and quantizer} 100 -120 0 0 0.55 0.55 {}
T {OTA chopper: CH toggles at every P1 rising edge (phase 1, after the comparator decision).
CH = 0: S -> MP1, VCM -> MP2 (gates GP1, GP2), diode MN3, output N2.
CH = 1: S -> MP2, VCM -> MP1, diode MN4, output N1.
The OTA offset and 1/f noise alternate in sign between cycles
and cancel in the charge balance.} 120 620 0 0 0.32 0.32 {}
T {Miller capacitor split: CM (20 x 8) always; CMB (20 x 15) in parallel only at RANGE 0/1.
RANGE[1] = 1 (RANGE 2/3): MNCM opens and CMB floats on OUT (no load);
the OTA is about 3x faster for the large electrodes of the wide settings.} 1460 150 0 0 0.32 0.32 {}
T {RANGE 2/3 boost (RANGE[1] = 1, R1N low): MS5 / MS7 connect the sources of MP5B / MP7B
to VDPWR, adding half again to the input pair's tail and to the pull-up of OUT (about +2.7 uA).
With electrodes above about 50 pF the OTA otherwise slews and settles too slowly in the 2 us
of phi2 at 250 kHz (2nd harmonic -65 dBc after layout).} 1620 770 0 0 0.32 0.32 {}
T {Bias generator} 2840 -1330 0 0 0.55 0.55 {}
T {RREF (24 x 10 um xhigh_po, about 1.77 Mohm) sets the current;
PB biases the OTA tail and output stage} 2840 -1285 0 0 0.32 0.32 {}
T {VCM divider} 160 990 0 0 0.55 0.55 {}
T {RANGE[1:0] (SL0..SL3) puts VCM on VDPWR/6, /12, /24 or /48} 160 1035 0 0 0.32 0.32 {}
T {Digital (sky130_fd_sc_hd): non-overlapping phases, chopper toggle, DAC switch decode, RANGE decode} 1600 1130 0 0 0.55 0.55 {}
T {Non-overlapping phases P1 / P2 (delay clkdlybuf4s50);
CH toggles on each P1 rising edge (chopper).} 1980 1630 0 0 0.32 0.32 {}
T {DAC switch decode: TCk = P2 & Ck;
TF0 = P2 & BIT (Q); TF1/TF2 add GAIN[1:0]} 3480 2100 0 0 0.32 0.32 {}
T {RANGE decode: SL0..SL3 select the divider tap;
R1N switches the OTA boost and the Miller split} 2460 1800 0 0 0.32 0.32 {}
C {devices/iopin.sym} -160 -1060 0 1 {name=p1 lab=VDPWR}
C {devices/iopin.sym} -160 -980 0 1 {name=p2 lab=VGND}
C {devices/ipin.sym} 1640 1300 0 0 {name=p3 lab=EN}
C {devices/ipin.sym} 1700 1260 0 0 {name=p4 lab=CLK}
C {devices/ipin.sym} 3580 1300 0 0 {name=p5 lab=C0}
C {devices/ipin.sym} 3580 1400 0 0 {name=p6 lab=C1}
C {devices/ipin.sym} 3580 1500 0 0 {name=p7 lab=C2}
C {devices/ipin.sym} 3580 1600 0 0 {name=p8 lab=C3}
C {devices/ipin.sym} 3580 1700 0 0 {name=p9 lab=C4}
C {devices/ipin.sym} 3940 1900 0 0 {name=p10 lab=G0}
C {devices/ipin.sym} 3940 2020 0 0 {name=p11 lab=G1}
C {devices/ipin.sym} 1800 1780 0 0 {name=p12 lab=R0}
C {devices/ipin.sym} 1800 1880 0 0 {name=p13 lab=R1}
C {devices/iopin.sym} 0 -440 0 1 {name=p14 lab=X}
C {devices/opin.sym} 3800 380 0 0 {name=p15 lab=BIT}
C {sky130_fd_pr/pfet3_01v8.sym} 3720 -1140 0 1 {name=MPEN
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
spiceprefix=X
body=VDPWR}
C {sky130_fd_pr/nfet3_01v8.sym} 3080 -160 0 0 {name=MNB0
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
spiceprefix=X
body=VGND}
C {sky130_fd_pr/nfet3_01v8.sym} 3280 -160 0 0 {name=MNOFF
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
spiceprefix=X
body=VGND}
C {sky130_fd_pr/nfet3_01v8.sym} 2960 -160 0 1 {name=MNB1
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
spiceprefix=X
body=VGND}
C {sky130_fd_pr/pfet3_01v8.sym} 2960 -1140 0 1 {name=MPB0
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
spiceprefix=X
body=VDPWR}
C {sky130_fd_pr/pfet3_01v8.sym} 3120 -1140 0 0 {name=MPOFF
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
spiceprefix=X
body=VDPWR}
C {sky130_fd_pr/pfet3_01v8.sym} 1240 1180 0 1 {name=MPDV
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
spiceprefix=X
body=VDPWR}
C {sky130_fd_pr/nfet3_01v8.sym} 240 1250 0 0 {name=MR0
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
spiceprefix=X
body=VGND}
C {sky130_fd_pr/nfet3_01v8.sym} 400 1650 0 0 {name=MR1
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
spiceprefix=X
body=VGND}
C {sky130_fd_pr/nfet3_01v8.sym} 560 1850 0 0 {name=MR2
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
spiceprefix=X
body=VGND}
C {sky130_fd_pr/nfet3_01v8.sym} 720 1950 0 0 {name=MR3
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
spiceprefix=X
body=VGND}
C {sky130_fd_pr/pfet3_01v8.sym} 1100 60 0 0 {name=MP5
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
spiceprefix=X
body=VDPWR}
C {sky130_fd_pr/pfet3_01v8.sym} 980 290 0 0 {name=MP1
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
spiceprefix=X
body=VDPWR}
C {sky130_fd_pr/pfet3_01v8.sym} 1220 290 0 0 {name=MP2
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
spiceprefix=X
body=VDPWR}
C {sky130_fd_pr/nfet3_01v8.sym} 1020 720 0 1 {name=MN3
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
spiceprefix=X
body=VGND}
C {sky130_fd_pr/nfet3_01v8.sym} 1220 720 0 0 {name=MN4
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
spiceprefix=X
body=VGND}
C {sky130_fd_pr/nfet3_01v8.sym} 2540 660 0 0 {name=MN6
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
spiceprefix=X
body=VGND}
C {sky130_fd_pr/pfet3_01v8.sym} 2540 60 0 0 {name=MP7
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
spiceprefix=X
body=VDPWR}
C {sky130_fd_pr/nfet3_01v8.sym} 2140 580 0 0 {name=MNZ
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
spiceprefix=X
body=VGND}
C {sky130_fd_pr/pfet3_01v8.sym} 3060 340 0 0 {name=MCP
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
spiceprefix=X
body=VDPWR}
C {sky130_fd_pr/nfet3_01v8.sym} 3060 460 0 0 {name=MCN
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
spiceprefix=X
body=VGND}
C {sky130_fd_pr/nfet3_01v8.sym} 2700 660 0 0 {name=MNOUT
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
spiceprefix=X
body=VGND}
C {sky130_fd_pr/nfet3_01v8.sym} -120 740 0 0 {name=MNSOFF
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
spiceprefix=X
body=VGND}
C {sky130_fd_pr/nfet3_01v8.sym} 120 -380 0 0 {name=MXD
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
spiceprefix=X
body=VGND}
C {sky130_fd_pr/nfet3_01v8.sym} 300 -380 0 0 {name=MXT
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
spiceprefix=X
body=VGND}
C {sky130_fd_pr/pfet3_01v8.sym} 540 -540 0 0 {name=MPC0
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
spiceprefix=X
body=VDPWR}
C {sky130_fd_pr/pfet3_01v8.sym} 780 -540 0 0 {name=MPC1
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
spiceprefix=X
body=VDPWR}
C {sky130_fd_pr/pfet3_01v8.sym} 1020 -540 0 0 {name=MPC2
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
spiceprefix=X
body=VDPWR}
C {sky130_fd_pr/pfet3_01v8.sym} 1260 -540 0 0 {name=MPC3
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
spiceprefix=X
body=VDPWR}
C {sky130_fd_pr/pfet3_01v8.sym} 1500 -540 0 0 {name=MPC4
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
spiceprefix=X
body=VDPWR}
C {sky130_fd_pr/nfet3_01v8.sym} 540 -300 0 0 {name=MNC0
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
spiceprefix=X
body=VGND}
C {sky130_fd_pr/nfet3_01v8.sym} 780 -300 0 0 {name=MNC1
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
spiceprefix=X
body=VGND}
C {sky130_fd_pr/nfet3_01v8.sym} 1020 -300 0 0 {name=MNC2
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
spiceprefix=X
body=VGND}
C {sky130_fd_pr/nfet3_01v8.sym} 1260 -300 0 0 {name=MNC3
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
spiceprefix=X
body=VGND}
C {sky130_fd_pr/nfet3_01v8.sym} 1500 -300 0 0 {name=MNC4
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
spiceprefix=X
body=VGND}
C {sky130_fd_pr/pfet3_01v8.sym} 1740 -540 0 0 {name=MPF0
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
spiceprefix=X
body=VDPWR}
C {sky130_fd_pr/pfet3_01v8.sym} 1980 -540 0 0 {name=MPF1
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
spiceprefix=X
body=VDPWR}
C {sky130_fd_pr/pfet3_01v8.sym} 2220 -540 0 0 {name=MPF2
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
spiceprefix=X
body=VDPWR}
C {sky130_fd_pr/nfet3_01v8.sym} 1740 -300 0 0 {name=MNF0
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
spiceprefix=X
body=VGND}
C {sky130_fd_pr/nfet3_01v8.sym} 1980 -300 0 0 {name=MNF1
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
spiceprefix=X
body=VGND}
C {sky130_fd_pr/nfet3_01v8.sym} 2220 -300 0 0 {name=MNF2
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
spiceprefix=X
body=VGND}
C {sky130_fd_pr/res_xhigh_po_0p35.sym} 3700 -1050 0 0 {name=RREF_0
L=10
model=res_xhigh_po_0p35
spiceprefix=X
mult=1}
C {sky130_fd_pr/res_xhigh_po_0p35.sym} 3700 -950 0 0 {name=RREF_1
L=10
model=res_xhigh_po_0p35
spiceprefix=X
mult=1}
C {sky130_fd_pr/res_xhigh_po_0p69.sym} 1220 1270 0 1 {name=RDIV_0
L=34.1
model=res_xhigh_po_0p69
spiceprefix=X
mult=1}
C {sky130_fd_pr/res_xhigh_po_0p69.sym} 1220 1370 0 1 {name=RDIV_1
L=34.1
model=res_xhigh_po_0p69
spiceprefix=X
mult=1}
C {sky130_fd_pr/res_xhigh_po_0p69.sym} 1220 1470 0 1 {name=RDIV_2
L=34.1
model=res_xhigh_po_0p69
spiceprefix=X
mult=1}
C {sky130_fd_pr/res_xhigh_po_0p69.sym} 1220 1570 0 1 {name=RDIV_3
L=34.1
model=res_xhigh_po_0p69
spiceprefix=X
mult=1}
C {sky130_fd_pr/res_xhigh_po_0p69.sym} 1220 1670 0 1 {name=RDIV_4
L=34.1
model=res_xhigh_po_0p69
spiceprefix=X
mult=1}
C {sky130_fd_pr/res_xhigh_po_0p69.sym} 1220 1770 0 1 {name=RDIV_5
L=34.1
model=res_xhigh_po_0p69
spiceprefix=X
mult=1}
C {sky130_fd_pr/res_xhigh_po_0p69.sym} 1220 1870 0 1 {name=RDIV_6
L=34.1
model=res_xhigh_po_0p69
spiceprefix=X
mult=1}
C {sky130_fd_pr/res_xhigh_po_0p69.sym} 1220 1970 0 1 {name=RDIV_7
L=34.1
model=res_xhigh_po_0p69
spiceprefix=X
mult=1}
C {sky130_fd_pr/res_xhigh_po_2p85.sym} 980 1270 0 1 {name=RDIVL_0
L=30
model=res_xhigh_po_2p85
spiceprefix=X
mult=1}
C {sky130_fd_pr/res_xhigh_po_2p85.sym} 980 1370 0 1 {name=RDIVL_1
L=30
model=res_xhigh_po_2p85
spiceprefix=X
mult=1}
C {sky130_fd_pr/res_xhigh_po_2p85.sym} 980 1470 0 1 {name=RDIVL_2
L=30
model=res_xhigh_po_2p85
spiceprefix=X
mult=1}
C {sky130_fd_pr/res_xhigh_po_2p85.sym} 980 1570 0 1 {name=RDIVL_3
L=30
model=res_xhigh_po_2p85
spiceprefix=X
mult=1}
C {sky130_fd_pr/res_xhigh_po_2p85.sym} 980 1670 0 1 {name=RDIVL_4
L=30
model=res_xhigh_po_2p85
spiceprefix=X
mult=1}
C {sky130_fd_pr/res_xhigh_po_2p85.sym} 980 1770 0 1 {name=RDIVL_5
L=30
model=res_xhigh_po_2p85
spiceprefix=X
mult=1}
C {sky130_fd_pr/res_xhigh_po_2p85.sym} 980 1870 0 1 {name=RDIVL_6
L=30
model=res_xhigh_po_2p85
spiceprefix=X
mult=1}
C {sky130_fd_pr/res_xhigh_po_2p85.sym} 980 1970 0 1 {name=RDIVL_7
L=30
model=res_xhigh_po_2p85
spiceprefix=X
mult=1}
C {sky130_fd_pr/cap_mim_m3_1.sym} 660 -400 0 0 {name=CC0 model=cap_mim_m3_1 W=10 L=10 MF=1 spiceprefix=X}
C {sky130_fd_pr/cap_mim_m3_1.sym} 900 -400 0 0 {name=CC1 model=cap_mim_m3_1 W=10 L=20 MF=1 spiceprefix=X}
C {sky130_fd_pr/cap_mim_m3_1.sym} 1140 -400 0 0 {name=CC2 model=cap_mim_m3_1 W=20 L=20 MF=1 spiceprefix=X}
C {sky130_fd_pr/cap_mim_m3_1.sym} 1380 -400 0 0 {name=CC3 model=cap_mim_m3_1 W=20 L=20 MF=2 spiceprefix=X}
C {sky130_fd_pr/cap_mim_m3_1.sym} 1620 -400 0 0 {name=CC4 model=cap_mim_m3_1 W=20 L=20 MF=4 spiceprefix=X}
C {sky130_fd_pr/cap_mim_m3_1.sym} 1860 -400 0 0 {name=CF0 model=cap_mim_m3_1 W=10 L=10 MF=1 spiceprefix=X}
C {sky130_fd_pr/cap_mim_m3_1.sym} 2100 -400 0 0 {name=CF1 model=cap_mim_m3_1 W=10 L=10 MF=1 spiceprefix=X}
C {sky130_fd_pr/cap_mim_m3_1.sym} 2340 -400 0 0 {name=CF2 model=cap_mim_m3_1 W=10 L=20 MF=1 spiceprefix=X}
C {sky130_fd_pr/cap_mim_m3_1.sym} 1500 900 3 0 {name=CINT model=cap_mim_m3_1 W=20 L=20 MF=4 spiceprefix=X}
C {sky130_fd_pr/cap_mim_m3_1.sym} 2260 470 2 0 {name=CM model=cap_mim_m3_1 W=20 L=8 MF=1 spiceprefix=X}
C {sky130_fd_pr/cap_mim_m3_1.sym} -20 1340 2 0 {name=CVT model=cap_mim_m3_1 W=10 L=10 MF=1 spiceprefix=X}
C {sky130_fd_pr/cap_mim_m3_1.sym} 100 2050 0 0 {name=CVB model=cap_mim_m3_1 W=20 L=25 MF=1 spiceprefix=X}
C {sky130_stdcells/inv_1.sym} 1800 1400 0 0 {name=xen VGND=VGND VNB=VGND VPB=VDPWR VPWR=VDPWR prefix=sky130_fd_sc_hd__ }
C {sky130_stdcells/and2_1.sym} 1800 1280 0 0 {name=xcg VGND=VGND VNB=VGND VPB=VDPWR VPWR=VDPWR prefix=sky130_fd_sc_hd__ }
C {sky130_stdcells/inv_1.sym} 2020 1560 0 0 {name=xcb VGND=VGND VNB=VGND VPB=VDPWR VPWR=VDPWR prefix=sky130_fd_sc_hd__ }
C {sky130_stdcells/nor2_1.sym} 2300 1300 0 0 {name=xn1 VGND=VGND VNB=VGND VPB=VDPWR VPWR=VDPWR prefix=sky130_fd_sc_hd__ }
C {sky130_stdcells/nor2_1.sym} 2300 1540 2 1 {name=xn2 VGND=VGND VNB=VGND VPB=VDPWR VPWR=VDPWR prefix=sky130_fd_sc_hd__ }
C {sky130_stdcells/clkdlybuf4s50_1.sym} 2480 1380 0 1 {name=xd1 VGND=VGND VNB=VGND VPB=VDPWR VPWR=VDPWR prefix=sky130_fd_sc_hd__ }
C {sky130_stdcells/clkdlybuf4s50_1.sym} 2480 1460 0 1 {name=xd2 VGND=VGND VNB=VGND VPB=VDPWR VPWR=VDPWR prefix=sky130_fd_sc_hd__ }
C {sky130_stdcells/inv_1.sym} 2700 1300 0 0 {name=xp1b VGND=VGND VNB=VGND VPB=VDPWR VPWR=VDPWR prefix=sky130_fd_sc_hd__ }
C {sky130_stdcells/and2_1.sym} 3660 1280 0 0 {name=xtc0 VGND=VGND VNB=VGND VPB=VDPWR VPWR=VDPWR prefix=sky130_fd_sc_hd__ }
C {sky130_stdcells/and2_1.sym} 3660 1380 0 0 {name=xtc1 VGND=VGND VNB=VGND VPB=VDPWR VPWR=VDPWR prefix=sky130_fd_sc_hd__ }
C {sky130_stdcells/and2_1.sym} 3660 1480 0 0 {name=xtc2 VGND=VGND VNB=VGND VPB=VDPWR VPWR=VDPWR prefix=sky130_fd_sc_hd__ }
C {sky130_stdcells/and2_1.sym} 3660 1580 0 0 {name=xtc3 VGND=VGND VNB=VGND VPB=VDPWR VPWR=VDPWR prefix=sky130_fd_sc_hd__ }
C {sky130_stdcells/and2_1.sym} 3660 1680 0 0 {name=xtc4 VGND=VGND VNB=VGND VPB=VDPWR VPWR=VDPWR prefix=sky130_fd_sc_hd__ }
C {sky130_stdcells/and2_1.sym} 3660 1780 0 0 {name=xtf0 VGND=VGND VNB=VGND VPB=VDPWR VPWR=VDPWR prefix=sky130_fd_sc_hd__ }
C {sky130_stdcells/and2_1.sym} 4020 1880 0 0 {name=xtf1 VGND=VGND VNB=VGND VPB=VDPWR VPWR=VDPWR prefix=sky130_fd_sc_hd__ }
C {sky130_stdcells/and2_1.sym} 4020 2000 0 0 {name=xtf2 VGND=VGND VNB=VGND VPB=VDPWR VPWR=VDPWR prefix=sky130_fd_sc_hd__ }
C {sky130_stdcells/inv_1.sym} 3220 400 0 0 {name=xcmp VGND=VGND VNB=VGND VPB=VDPWR VPWR=VDPWR prefix=sky130_fd_sc_hd__ }
C {sky130_stdcells/dfrtp_1.sym} 3520 400 0 0 {name=xff VGND=VGND VNB=VGND VPB=VDPWR VPWR=VDPWR prefix=sky130_fd_sc_hd__ }
C {sky130_stdcells/buf_2.sym} 3720 380 0 0 {name=xob VGND=VGND VNB=VGND VPB=VDPWR VPWR=VDPWR prefix=sky130_fd_sc_hd__ }
C {sky130_stdcells/inv_1.sym} 1900 1820 0 0 {name=xr0n VGND=VGND VNB=VGND VPB=VDPWR VPWR=VDPWR prefix=sky130_fd_sc_hd__ }
C {sky130_stdcells/inv_1.sym} 1900 1920 0 0 {name=xr1n VGND=VGND VNB=VGND VPB=VDPWR VPWR=VDPWR prefix=sky130_fd_sc_hd__ }
C {sky130_stdcells/nor2_1.sym} 2340 2020 0 0 {name=xsl0 VGND=VGND VNB=VGND VPB=VDPWR VPWR=VDPWR prefix=sky130_fd_sc_hd__ }
C {sky130_stdcells/nor2_1.sym} 2340 2140 0 0 {name=xsl1 VGND=VGND VNB=VGND VPB=VDPWR VPWR=VDPWR prefix=sky130_fd_sc_hd__ }
C {sky130_stdcells/nor2_1.sym} 2340 2260 0 0 {name=xsl2 VGND=VGND VNB=VGND VPB=VDPWR VPWR=VDPWR prefix=sky130_fd_sc_hd__ }
C {sky130_stdcells/and2_1.sym} 2340 2380 0 0 {name=xsl3 VGND=VGND VNB=VGND VPB=VDPWR VPWR=VDPWR prefix=sky130_fd_sc_hd__ }
C {sky130_fd_pr/nfet3_01v8.sym} 180 420 2 1 {name=MCHA1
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
spiceprefix=X
body=VGND}
C {sky130_fd_pr/nfet3_01v8.sym} 360 420 2 1 {name=MCHB1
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
spiceprefix=X
body=VGND}
C {sky130_fd_pr/nfet3_01v8.sym} 540 420 2 1 {name=MCHA2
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
spiceprefix=X
body=VGND}
C {sky130_fd_pr/nfet3_01v8.sym} 720 420 2 1 {name=MCHB2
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
spiceprefix=X
body=VGND}
C {sky130_fd_pr/nfet3_01v8.sym} 1400 580 0 0 {name=MCHAM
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
spiceprefix=X
body=VGND}
C {sky130_fd_pr/nfet3_01v8.sym} 1580 580 0 0 {name=MCHBM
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
spiceprefix=X
body=VGND}
C {sky130_fd_pr/nfet3_01v8.sym} 1940 580 0 0 {name=MCHAO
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
spiceprefix=X
body=VGND}
C {sky130_fd_pr/nfet3_01v8.sym} 1760 580 0 0 {name=MCHBO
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
spiceprefix=X
body=VGND}
C {sky130_stdcells/dfrtp_1.sym} 3000 1420 0 0 {name=xch VGND=VGND VNB=VGND VPB=VDPWR VPWR=VDPWR prefix=sky130_fd_sc_hd__ }
C {sky130_stdcells/inv_1.sym} 3000 1500 0 1 {name=xchb VGND=VGND VNB=VGND VPB=VDPWR VPWR=VDPWR prefix=sky130_fd_sc_hd__ }
C {sky130_fd_pr/res_xhigh_po_0p35.sym} 3700 -850 0 0 {name=RREF_2
L=10
model=res_xhigh_po_0p35
spiceprefix=X
mult=1}
C {sky130_fd_pr/res_xhigh_po_0p35.sym} 3700 -750 0 0 {name=RREF_3
L=10
model=res_xhigh_po_0p35
spiceprefix=X
mult=1}
C {sky130_fd_pr/res_xhigh_po_0p35.sym} 3700 -650 0 0 {name=RREF_4
L=10
model=res_xhigh_po_0p35
spiceprefix=X
mult=1}
C {sky130_fd_pr/res_xhigh_po_0p35.sym} 3700 -550 0 0 {name=RREF_5
L=10
model=res_xhigh_po_0p35
spiceprefix=X
mult=1}
C {sky130_fd_pr/res_xhigh_po_0p35.sym} 3700 -450 0 0 {name=RREF_6
L=10
model=res_xhigh_po_0p35
spiceprefix=X
mult=1}
C {sky130_fd_pr/res_xhigh_po_0p35.sym} 3700 -350 0 0 {name=RREF_7
L=10
model=res_xhigh_po_0p35
spiceprefix=X
mult=1}
C {sky130_fd_pr/res_xhigh_po_0p35.sym} 3540 -350 2 1 {name=RREF_8
L=10
model=res_xhigh_po_0p35
spiceprefix=X
mult=1}
C {sky130_fd_pr/res_xhigh_po_0p35.sym} 3540 -450 2 1 {name=RREF_9
L=10
model=res_xhigh_po_0p35
spiceprefix=X
mult=1}
C {sky130_fd_pr/res_xhigh_po_0p35.sym} 3540 -550 2 1 {name=RREF_10
L=10
model=res_xhigh_po_0p35
spiceprefix=X
mult=1}
C {sky130_fd_pr/res_xhigh_po_0p35.sym} 3540 -650 2 1 {name=RREF_11
L=10
model=res_xhigh_po_0p35
spiceprefix=X
mult=1}
C {sky130_fd_pr/res_xhigh_po_0p35.sym} 3540 -750 2 1 {name=RREF_12
L=10
model=res_xhigh_po_0p35
spiceprefix=X
mult=1}
C {sky130_fd_pr/res_xhigh_po_0p35.sym} 3540 -850 2 1 {name=RREF_13
L=10
model=res_xhigh_po_0p35
spiceprefix=X
mult=1}
C {sky130_fd_pr/res_xhigh_po_0p35.sym} 3540 -950 2 1 {name=RREF_14
L=10
model=res_xhigh_po_0p35
spiceprefix=X
mult=1}
C {sky130_fd_pr/res_xhigh_po_0p35.sym} 3540 -1050 2 1 {name=RREF_15
L=10
model=res_xhigh_po_0p35
spiceprefix=X
mult=1}
C {sky130_fd_pr/res_xhigh_po_0p35.sym} 3380 -1050 0 0 {name=RREF_16
L=10
model=res_xhigh_po_0p35
spiceprefix=X
mult=1}
C {sky130_fd_pr/res_xhigh_po_0p35.sym} 3380 -950 0 0 {name=RREF_17
L=10
model=res_xhigh_po_0p35
spiceprefix=X
mult=1}
C {sky130_fd_pr/res_xhigh_po_0p35.sym} 3380 -850 0 0 {name=RREF_18
L=10
model=res_xhigh_po_0p35
spiceprefix=X
mult=1}
C {sky130_fd_pr/res_xhigh_po_0p35.sym} 3380 -750 0 0 {name=RREF_19
L=10
model=res_xhigh_po_0p35
spiceprefix=X
mult=1}
C {sky130_fd_pr/res_xhigh_po_0p35.sym} 3380 -650 0 0 {name=RREF_20
L=10
model=res_xhigh_po_0p35
spiceprefix=X
mult=1}
C {sky130_fd_pr/res_xhigh_po_0p35.sym} 3380 -550 0 0 {name=RREF_21
L=10
model=res_xhigh_po_0p35
spiceprefix=X
mult=1}
C {sky130_fd_pr/res_xhigh_po_0p35.sym} 3380 -450 0 0 {name=RREF_22
L=10
model=res_xhigh_po_0p35
spiceprefix=X
mult=1}
C {sky130_fd_pr/res_xhigh_po_0p35.sym} 3380 -350 0 0 {name=RREF_23
L=10
model=res_xhigh_po_0p35
spiceprefix=X
mult=1}
C {sky130_fd_pr/cap_mim_m3_1.sym} 2440 370 2 0 {name=CMB model=cap_mim_m3_1 W=20 L=15 MF=1 spiceprefix=X}
C {sky130_fd_pr/nfet3_01v8.sym} 2420 470 2 1 {name=MNCM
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
spiceprefix=X
body=VGND}
C {sky130_fd_pr/pfet3_01v8.sym} 1360 180 0 0 {name=MP5B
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
spiceprefix=X
body=VDPWR}
C {sky130_fd_pr/pfet3_01v8.sym} 1360 60 0 0 {name=MS5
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
spiceprefix=X
body=VDPWR}
C {sky130_fd_pr/pfet3_01v8.sym} 2700 180 0 0 {name=MP7B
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
spiceprefix=X
body=VDPWR}
C {sky130_fd_pr/pfet3_01v8.sym} 2700 60 0 0 {name=MS7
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
spiceprefix=X
body=VDPWR}
N -160 -1060 -80 -1060 {lab=VDPWR}
N -160 -980 -80 -980 {lab=VGND}
N 0 -440 140 -440 {lab=X}
N 140 -440 320 -440 {lab=X}
N 140 -410 140 -440 {lab=X}
N 320 -410 320 -440 {lab=X}
N 100 -380 80 -380 {lab=P1}
N 280 -380 260 -380 {lab=P2}
N 320 -350 320 -220 {lab=S}
N 560 -570 560 -600 {lab=VDPWR}
N 560 -510 560 -430 {lab=CT0}
N 560 -430 560 -330 {lab=CT0}
N 560 -430 660 -430 {lab=CT0}
N 520 -540 500 -540 {lab=P1B}
N 520 -300 500 -300 {lab=TC0}
N 560 -270 560 -220 {lab=S}
N 800 -570 800 -600 {lab=VDPWR}
N 800 -510 800 -430 {lab=CT1}
N 800 -430 800 -330 {lab=CT1}
N 800 -430 900 -430 {lab=CT1}
N 760 -540 740 -540 {lab=P1B}
N 760 -300 740 -300 {lab=TC1}
N 800 -270 800 -220 {lab=S}
N 1040 -570 1040 -600 {lab=VDPWR}
N 1040 -510 1040 -430 {lab=CT2}
N 1040 -430 1040 -330 {lab=CT2}
N 1040 -430 1140 -430 {lab=CT2}
N 1000 -540 980 -540 {lab=P1B}
N 1000 -300 980 -300 {lab=TC2}
N 1040 -270 1040 -220 {lab=S}
N 1280 -570 1280 -600 {lab=VDPWR}
N 1280 -510 1280 -430 {lab=CT3}
N 1280 -430 1280 -330 {lab=CT3}
N 1280 -430 1380 -430 {lab=CT3}
N 1240 -540 1220 -540 {lab=P1B}
N 1240 -300 1220 -300 {lab=TC3}
N 1280 -270 1280 -220 {lab=S}
N 1520 -570 1520 -600 {lab=VDPWR}
N 1520 -510 1520 -430 {lab=CT4}
N 1520 -430 1520 -330 {lab=CT4}
N 1520 -430 1620 -430 {lab=CT4}
N 1480 -540 1460 -540 {lab=P1B}
N 1480 -300 1460 -300 {lab=TC4}
N 1520 -270 1520 -220 {lab=S}
N 1760 -570 1760 -600 {lab=VDPWR}
N 1760 -510 1760 -430 {lab=FT0}
N 1760 -430 1760 -330 {lab=FT0}
N 1760 -430 1860 -430 {lab=FT0}
N 1720 -540 1700 -540 {lab=P1B}
N 1720 -300 1700 -300 {lab=TF0}
N 1760 -270 1760 -220 {lab=S}
N 2000 -570 2000 -600 {lab=VDPWR}
N 2000 -510 2000 -430 {lab=FT1}
N 2000 -430 2000 -330 {lab=FT1}
N 2000 -430 2100 -430 {lab=FT1}
N 1960 -540 1940 -540 {lab=P1B}
N 1960 -300 1940 -300 {lab=TF1}
N 2000 -270 2000 -220 {lab=S}
N 2240 -570 2240 -600 {lab=VDPWR}
N 2240 -510 2240 -430 {lab=FT2}
N 2240 -430 2240 -330 {lab=FT2}
N 2240 -430 2340 -430 {lab=FT2}
N 2200 -540 2180 -540 {lab=P1B}
N 2200 -300 2180 -300 {lab=TF2}
N 2240 -270 2240 -220 {lab=S}
N 500 -600 560 -600 {lab=VDPWR}
N 560 -600 800 -600 {lab=VDPWR}
N 800 -600 1040 -600 {lab=VDPWR}
N 1040 -600 1280 -600 {lab=VDPWR}
N 1280 -600 1520 -600 {lab=VDPWR}
N 1520 -600 1760 -600 {lab=VDPWR}
N 1760 -600 2000 -600 {lab=VDPWR}
N 2000 -600 2240 -600 {lab=VDPWR}
N 40 -220 320 -220 {lab=S}
N 320 -220 560 -220 {lab=S}
N 560 -220 800 -220 {lab=S}
N 800 -220 1040 -220 {lab=S}
N 1040 -220 1280 -220 {lab=S}
N 1280 -220 1520 -220 {lab=S}
N 1520 -220 1760 -220 {lab=S}
N 1760 -220 2000 -220 {lab=S}
N 2000 -220 2240 -220 {lab=S}
N 160 420 140 420 {lab=CHB}
N 340 420 320 420 {lab=CH}
N 520 420 500 420 {lab=CHB}
N 700 420 680 420 {lab=CH}
N 200 450 200 500 {lab=S}
N 740 450 740 500 {lab=S}
N 380 450 380 540 {lab=VCM}
N 560 450 560 540 {lab=VCM}
N 40 -220 40 500 {lab=S}
N 40 500 200 500 {lab=S}
N 200 500 740 500 {lab=S}
N 200 390 200 290 {lab=GP1}
N 380 390 380 290 {lab=GP1}
N 560 390 560 340 {lab=GP2}
N 740 390 740 340 {lab=GP2}
N 200 290 380 290 {lab=GP1}
N 380 290 960 290 {lab=GP1}
N 560 340 740 340 {lab=GP2}
N 740 340 1180 340 {lab=GP2}
N 1180 340 1180 290 {lab=GP2}
N 1180 290 1200 290 {lab=GP2}
N 1000 260 1000 230 {lab=TAIL}
N 1240 260 1240 230 {lab=TAIL}
N 1120 90 1120 230 {lab=TAIL}
N 1380 210 1380 230 {lab=TAIL}
N 1000 230 1120 230 {lab=TAIL}
N 1120 230 1240 230 {lab=TAIL}
N 1240 230 1380 230 {lab=TAIL}
N 1380 90 1380 150 {lab=P5S}
N 1340 60 1320 60 {lab=R1N}
N 1000 320 1000 440 {lab=N1}
N 1000 440 1000 690 {lab=N1}
N 1240 320 1240 470 {lab=N2}
N 1240 470 1240 690 {lab=N2}
N 1380 580 1360 580 {lab=CHB}
N 1560 580 1540 580 {lab=CH}
N 1740 580 1720 580 {lab=CH}
N 1920 580 1900 580 {lab=CHB}
N 1000 440 1420 440 {lab=N1}
N 1420 440 1780 440 {lab=N1}
N 1240 470 1600 470 {lab=N2}
N 1600 470 1960 470 {lab=N2}
N 1420 550 1420 440 {lab=N1}
N 1780 550 1780 440 {lab=N1}
N 1600 550 1600 470 {lab=N2}
N 1960 550 1960 470 {lab=N2}
N 1420 610 1420 660 {lab=NG}
N 1600 610 1600 660 {lab=NG}
N 1600 660 1420 660 {lab=NG}
N 1420 660 1120 660 {lab=NG}
N 1120 660 1120 720 {lab=NG}
N 1040 720 1120 720 {lab=NG}
N 1120 720 1200 720 {lab=NG}
N 1780 610 1780 660 {lab=N2X}
N 1960 610 1960 660 {lab=N2X}
N 1780 660 1960 660 {lab=N2X}
N 1960 660 2160 660 {lab=N2X}
N 2160 660 2520 660 {lab=N2X}
N 2160 610 2160 660 {lab=N2X}
N 2120 580 2100 580 {lab=VDPWR}
N 2100 580 2100 560 {lab=VDPWR}
N 2160 550 2160 500 {lab=NZ}
N 2160 500 2260 500 {lab=NZ}
N 2260 500 2440 500 {lab=NZ}
N 2400 470 2380 470 {lab=R1N}
N 2440 440 2440 400 {lab=CMB}
N 2260 440 2260 270 {lab=OUT}
N 2440 340 2440 270 {lab=OUT}
N 2720 90 2720 150 {lab=P7S}
N 2680 60 2660 60 {lab=R1N}
N 2680 660 2660 660 {lab=EN_N}
N 2560 90 2560 270 {lab=OUT}
N 2560 630 2560 270 {lab=OUT}
N 2720 210 2720 270 {lab=OUT}
N 2720 630 2720 270 {lab=OUT}
N 2260 270 2440 270 {lab=OUT}
N 2440 270 2560 270 {lab=OUT}
N 2560 270 2720 270 {lab=OUT}
N 2720 270 2880 270 {lab=OUT}
N 2880 270 2940 270 {lab=OUT}
N 1100 0 1120 0 {lab=VDPWR}
N 1120 0 1380 0 {lab=VDPWR}
N 1380 0 2560 0 {lab=VDPWR}
N 2560 0 2720 0 {lab=VDPWR}
N 1120 30 1120 0 {lab=VDPWR}
N 1380 30 1380 0 {lab=VDPWR}
N 2560 30 2560 0 {lab=VDPWR}
N 2720 30 2720 0 {lab=VDPWR}
N 1080 60 1080 110 {lab=PB}
N 1340 180 1340 110 {lab=PB}
N 2520 60 2520 110 {lab=PB}
N 2680 180 2680 110 {lab=PB}
N 1080 110 1340 110 {lab=PB}
N 1340 110 2520 110 {lab=PB}
N 2520 110 2680 110 {lab=PB}
N 2680 110 2860 110 {lab=PB}
N 40 500 40 660 {lab=S}
N 40 660 40 900 {lab=S}
N 40 900 1470 900 {lab=S}
N 2880 270 2880 900 {lab=OUT}
N 2880 900 1530 900 {lab=OUT}
N -100 710 -100 660 {lab=S}
N -100 660 40 660 {lab=S}
N -140 740 -160 740 {lab=EN_N}
N 3080 310 3080 290 {lab=VDPWR}
N 2940 270 2940 400 {lab=OUT}
N 2940 400 3020 400 {lab=OUT}
N 3040 340 3020 340 {lab=OUT}
N 3020 340 3020 400 {lab=OUT}
N 3020 400 3020 460 {lab=OUT}
N 3020 460 3040 460 {lab=OUT}
N 3080 370 3080 400 {lab=CMPN}
N 3080 400 3080 430 {lab=CMPN}
N 3080 400 3180 400 {lab=CMPN}
N 3260 400 3430 400 {lab=CMP}
N 3430 380 3410 380 {lab=CLKGB}
N 3430 420 3410 420 {lab=EN}
N 3610 380 3680 380 {lab=Q}
N 3760 380 3800 380 {lab=BIT}
N 2940 -1170 2940 -1200 {lab=VDPWR}
N 3140 -1170 3140 -1200 {lab=VDPWR}
N 3700 -1170 3700 -1200 {lab=VDPWR}
N 2880 -1200 2940 -1200 {lab=VDPWR}
N 2940 -1200 3140 -1200 {lab=VDPWR}
N 3140 -1200 3700 -1200 {lab=VDPWR}
N 3100 -1140 3080 -1140 {lab=EN}
N 3740 -1140 3760 -1140 {lab=EN_N}
N 2980 -1140 3000 -1140 {lab=PB}
N 3000 -1140 3000 -1080 {lab=PB}
N 2940 -1110 2940 -1080 {lab=PB}
N 2940 -1080 3000 -1080 {lab=PB}
N 3000 -1080 3140 -1080 {lab=PB}
N 3140 -1110 3140 -1080 {lab=PB}
N 3700 -1020 3700 -1000 {lab=RR1}
N 3700 -1000 3700 -980 {lab=RR1}
N 3700 -920 3700 -900 {lab=RR2}
N 3700 -900 3700 -880 {lab=RR2}
N 3700 -820 3700 -800 {lab=RR3}
N 3700 -800 3700 -780 {lab=RR3}
N 3700 -720 3700 -700 {lab=RR4}
N 3700 -700 3700 -680 {lab=RR4}
N 3700 -620 3700 -600 {lab=RR5}
N 3700 -600 3700 -580 {lab=RR5}
N 3700 -520 3700 -500 {lab=RR6}
N 3700 -500 3700 -480 {lab=RR6}
N 3700 -420 3700 -400 {lab=RR7}
N 3700 -400 3700 -380 {lab=RR7}
N 3680 -1050 3680 -350 {lab=VGND}
N 3680 -350 3680 -320 {lab=VGND}
N 3540 -380 3540 -400 {lab=RR9}
N 3540 -400 3540 -420 {lab=RR9}
N 3540 -480 3540 -500 {lab=RR10}
N 3540 -500 3540 -520 {lab=RR10}
N 3540 -580 3540 -600 {lab=RR11}
N 3540 -600 3540 -620 {lab=RR11}
N 3540 -680 3540 -700 {lab=RR12}
N 3540 -700 3540 -720 {lab=RR12}
N 3540 -780 3540 -800 {lab=RR13}
N 3540 -800 3540 -820 {lab=RR13}
N 3540 -880 3540 -900 {lab=RR14}
N 3540 -900 3540 -920 {lab=RR14}
N 3540 -980 3540 -1000 {lab=RR15}
N 3540 -1000 3540 -1020 {lab=RR15}
N 3520 -1050 3520 -350 {lab=VGND}
N 3520 -350 3520 -320 {lab=VGND}
N 3380 -1020 3380 -1000 {lab=RR17}
N 3380 -1000 3380 -980 {lab=RR17}
N 3380 -920 3380 -900 {lab=RR18}
N 3380 -900 3380 -880 {lab=RR18}
N 3380 -820 3380 -800 {lab=RR19}
N 3380 -800 3380 -780 {lab=RR19}
N 3380 -720 3380 -700 {lab=RR20}
N 3380 -700 3380 -680 {lab=RR20}
N 3380 -620 3380 -600 {lab=RR21}
N 3380 -600 3380 -580 {lab=RR21}
N 3380 -520 3380 -500 {lab=RR22}
N 3380 -500 3380 -480 {lab=RR22}
N 3380 -420 3380 -400 {lab=RR23}
N 3380 -400 3380 -380 {lab=RR23}
N 3360 -1050 3360 -350 {lab=VGND}
N 3360 -350 3360 -320 {lab=VGND}
N 3700 -1110 3700 -1080 {lab=RT}
N 3700 -320 3700 -280 {lab=RR8}
N 3700 -280 3540 -280 {lab=RR8}
N 3540 -280 3540 -320 {lab=RR8}
N 3540 -1080 3540 -1100 {lab=RR16}
N 3540 -1100 3380 -1100 {lab=RR16}
N 3380 -1100 3380 -1080 {lab=RR16}
N 2940 -1080 2940 -240 {lab=PB}
N 2940 -240 2940 -190 {lab=PB}
N 2940 -240 2860 -240 {lab=PB}
N 2860 -240 2860 110 {lab=PB}
N 2980 -160 3040 -160 {lab=NB}
N 3040 -160 3060 -160 {lab=NB}
N 3100 -190 3100 -220 {lab=NB}
N 3100 -220 3040 -220 {lab=NB}
N 3040 -220 3040 -160 {lab=NB}
N 3100 -220 3300 -220 {lab=NB}
N 3300 -220 3300 -190 {lab=NB}
N 3380 -320 3380 -220 {lab=NB}
N 3380 -220 3300 -220 {lab=NB}
N 3260 -160 3240 -160 {lab=EN_N}
N 1220 1150 1220 1120 {lab=VDPWR}
N 1260 1180 1280 1180 {lab=EN_N}
N 1220 1300 1220 1320 {lab=RD1}
N 1220 1320 1220 1340 {lab=RD1}
N 1220 1400 1220 1420 {lab=RD2}
N 1220 1420 1220 1440 {lab=RD2}
N 1220 1500 1220 1520 {lab=RD3}
N 1220 1520 1220 1540 {lab=RD3}
N 1220 1600 1220 1620 {lab=RD4}
N 1220 1620 1220 1640 {lab=RD4}
N 1220 1700 1220 1720 {lab=RD5}
N 1220 1720 1220 1740 {lab=RD5}
N 1220 1800 1220 1820 {lab=RD6}
N 1220 1820 1220 1840 {lab=RD6}
N 1220 1900 1220 1920 {lab=RD7}
N 1220 1920 1220 1940 {lab=RD7}
N 980 1300 980 1320 {lab=RL1}
N 980 1320 980 1340 {lab=RL1}
N 980 1400 980 1420 {lab=RL2}
N 980 1420 980 1440 {lab=RL2}
N 980 1500 980 1520 {lab=RL3}
N 980 1520 980 1540 {lab=RL3}
N 980 1600 980 1620 {lab=V12}
N 980 1620 980 1640 {lab=V12}
N 980 1700 980 1720 {lab=RL5}
N 980 1720 980 1740 {lab=RL5}
N 980 1800 980 1820 {lab=V24}
N 980 1820 980 1840 {lab=V24}
N 980 1900 980 1920 {lab=V48}
N 980 1920 980 1940 {lab=V48}
N 1220 1210 1220 1240 {lab=DT}
N 980 1620 420 1620 {lab=V12}
N 980 1820 580 1820 {lab=V24}
N 980 1920 740 1920 {lab=V48}
N 1000 1270 1000 1970 {lab=VGND}
N 1000 1970 1000 2020 {lab=VGND}
N 1240 1270 1240 1970 {lab=VGND}
N 1240 1970 1240 2020 {lab=VGND}
N 980 2000 980 2020 {lab=VGND}
N 980 2020 1000 2020 {lab=VGND}
N 1220 2000 1220 2020 {lab=V6}
N 1220 2020 1100 2020 {lab=V6}
N 1100 2020 1100 1220 {lab=V6}
N 1100 1220 980 1220 {lab=V6}
N 980 1220 260 1220 {lab=V6}
N 980 1220 980 1240 {lab=V6}
N 220 1250 200 1250 {lab=SL0}
N 260 1280 100 1280 {lab=VCM}
N 380 1650 360 1650 {lab=SL1}
N 420 1680 100 1680 {lab=VCM}
N 540 1850 520 1850 {lab=SL2}
N 580 1880 100 1880 {lab=VCM}
N 700 1950 680 1950 {lab=SL3}
N 740 1980 100 1980 {lab=VCM}
N 100 1280 100 1370 {lab=VCM}
N 100 1370 100 1680 {lab=VCM}
N 100 1680 100 1880 {lab=VCM}
N 100 1880 100 1980 {lab=VCM}
N 100 1980 100 2020 {lab=VCM}
N 100 1370 -20 1370 {lab=VCM}
N 100 1280 100 540 {lab=VCM}
N 100 540 380 540 {lab=VCM}
N 380 540 560 540 {lab=VCM}
N 1700 1260 1740 1260 {lab=CLK}
N 1640 1300 1700 1300 {lab=EN}
N 1700 1300 1740 1300 {lab=EN}
N 1700 1300 1700 1400 {lab=EN}
N 1700 1400 1760 1400 {lab=EN}
N 1840 1400 1880 1400 {lab=EN_N}
N 1860 1280 1940 1280 {lab=CLKG}
N 1940 1280 2240 1280 {lab=CLKG}
N 1940 1280 1940 1560 {lab=CLKG}
N 1940 1560 1980 1560 {lab=CLKG}
N 2060 1560 2240 1560 {lab=CLKGB}
N 2360 1300 2560 1300 {lab=P1}
N 2560 1300 2620 1300 {lab=P1}
N 2620 1300 2660 1300 {lab=P1}
N 2560 1300 2560 1380 {lab=P1}
N 2560 1380 2520 1380 {lab=P1}
N 2360 1540 2560 1540 {lab=P2}
N 2560 1540 3500 1540 {lab=P2}
N 2560 1540 2560 1460 {lab=P2}
N 2560 1460 2520 1460 {lab=P2}
N 2440 1380 2200 1380 {lab=D1}
N 2200 1380 2200 1520 {lab=D1}
N 2200 1520 2240 1520 {lab=D1}
N 2440 1460 2180 1460 {lab=D2}
N 2180 1460 2180 1320 {lab=D2}
N 2180 1320 2240 1320 {lab=D2}
N 2740 1300 2780 1300 {lab=P1B}
N 2620 1300 2620 1400 {lab=P1}
N 2620 1400 2910 1400 {lab=P1}
N 2910 1440 2890 1440 {lab=EN}
N 3090 1400 3120 1400 {lab=CH}
N 3120 1400 3180 1400 {lab=CH}
N 3120 1400 3120 1500 {lab=CH}
N 3120 1500 3040 1500 {lab=CH}
N 2960 1500 2840 1500 {lab=CHB}
N 2840 1500 2840 1420 {lab=CHB}
N 2840 1420 2910 1420 {lab=CHB}
N 3500 1260 3600 1260 {lab=P2}
N 3580 1300 3600 1300 {lab=C0}
N 3720 1280 3760 1280 {lab=TC0}
N 3500 1360 3600 1360 {lab=P2}
N 3580 1400 3600 1400 {lab=C1}
N 3720 1380 3760 1380 {lab=TC1}
N 3500 1460 3600 1460 {lab=P2}
N 3580 1500 3600 1500 {lab=C2}
N 3720 1480 3760 1480 {lab=TC2}
N 3500 1560 3600 1560 {lab=P2}
N 3580 1600 3600 1600 {lab=C3}
N 3720 1580 3760 1580 {lab=TC3}
N 3500 1660 3600 1660 {lab=P2}
N 3580 1700 3600 1700 {lab=C4}
N 3720 1680 3760 1680 {lab=TC4}
N 3500 1760 3600 1760 {lab=P2}
N 3600 1800 3580 1800 {lab=Q}
N 3500 1260 3500 1360 {lab=P2}
N 3500 1360 3500 1460 {lab=P2}
N 3500 1460 3500 1540 {lab=P2}
N 3500 1540 3500 1560 {lab=P2}
N 3500 1560 3500 1660 {lab=P2}
N 3500 1660 3500 1760 {lab=P2}
N 3720 1780 3800 1780 {lab=TF0}
N 3800 1780 3840 1780 {lab=TF0}
N 3800 1780 3800 1860 {lab=TF0}
N 3800 1860 3960 1860 {lab=TF0}
N 3800 1860 3800 1980 {lab=TF0}
N 3800 1980 3960 1980 {lab=TF0}
N 3940 1900 3960 1900 {lab=G0}
N 4080 1880 4120 1880 {lab=TF1}
N 3940 2020 3960 2020 {lab=G1}
N 4080 2000 4120 2000 {lab=TF2}
N 1800 1780 1840 1780 {lab=R0}
N 1840 1780 2000 1780 {lab=R0}
N 1840 1780 1840 1820 {lab=R0}
N 1840 1820 1860 1820 {lab=R0}
N 1940 1820 2040 1820 {lab=R0N}
N 1800 1880 1840 1880 {lab=R1}
N 1840 1880 2080 1880 {lab=R1}
N 1840 1880 1840 1920 {lab=R1}
N 1840 1920 1860 1920 {lab=R1}
N 1940 1920 2120 1920 {lab=R1N}
N 2000 2000 2280 2000 {lab=R0}
N 2080 2040 2280 2040 {lab=R1}
N 2400 2020 2440 2020 {lab=SL0}
N 2040 2120 2280 2120 {lab=R0N}
N 2080 2160 2280 2160 {lab=R1}
N 2400 2140 2440 2140 {lab=SL1}
N 2000 2240 2280 2240 {lab=R0}
N 2120 2280 2280 2280 {lab=R1N}
N 2400 2260 2440 2260 {lab=SL2}
N 2000 2360 2280 2360 {lab=R0}
N 2080 2400 2280 2400 {lab=R1}
N 2400 2380 2440 2380 {lab=SL3}
N 2000 1780 2000 2000 {lab=R0}
N 2000 2000 2000 2240 {lab=R0}
N 2000 2240 2000 2360 {lab=R0}
N 2040 1820 2040 2120 {lab=R0N}
N 2080 1880 2080 2040 {lab=R1}
N 2080 2040 2080 2160 {lab=R1}
N 2080 2160 2080 2400 {lab=R1}
N 2120 1920 2120 2280 {lab=R1N}
C {devices/vdd.sym} -80 -1060 0 0 {name=l1 global=false lab=VDPWR}
C {devices/gnd.sym} -80 -980 0 0 {name=l2 global=false lab=VGND}
C {devices/lab_pin.sym} 80 -380 0 0 {name=l3 sig_type=std_logic lab=P1}
C {devices/lab_pin.sym} 260 -380 0 0 {name=l4 sig_type=std_logic lab=P2}
C {devices/gnd.sym} 140 -350 0 0 {name=l5 global=false lab=VGND}
C {devices/lab_wire.sym} 620 -430 0 0 {name=l6 sig_type=std_logic lab=CT0}
C {devices/gnd.sym} 660 -370 0 0 {name=l7 global=false lab=VGND}
C {devices/lab_pin.sym} 500 -540 0 0 {name=l8 sig_type=std_logic lab=P1B}
C {devices/lab_pin.sym} 500 -300 0 0 {name=l9 sig_type=std_logic lab=TC0}
C {devices/lab_wire.sym} 860 -430 0 0 {name=l10 sig_type=std_logic lab=CT1}
C {devices/gnd.sym} 900 -370 0 0 {name=l11 global=false lab=VGND}
C {devices/lab_pin.sym} 740 -540 0 0 {name=l12 sig_type=std_logic lab=P1B}
C {devices/lab_pin.sym} 740 -300 0 0 {name=l13 sig_type=std_logic lab=TC1}
C {devices/lab_wire.sym} 1100 -430 0 0 {name=l14 sig_type=std_logic lab=CT2}
C {devices/gnd.sym} 1140 -370 0 0 {name=l15 global=false lab=VGND}
C {devices/lab_pin.sym} 980 -540 0 0 {name=l16 sig_type=std_logic lab=P1B}
C {devices/lab_pin.sym} 980 -300 0 0 {name=l17 sig_type=std_logic lab=TC2}
C {devices/lab_wire.sym} 1340 -430 0 0 {name=l18 sig_type=std_logic lab=CT3}
C {devices/gnd.sym} 1380 -370 0 0 {name=l19 global=false lab=VGND}
C {devices/lab_pin.sym} 1220 -540 0 0 {name=l20 sig_type=std_logic lab=P1B}
C {devices/lab_pin.sym} 1220 -300 0 0 {name=l21 sig_type=std_logic lab=TC3}
C {devices/lab_wire.sym} 1580 -430 0 0 {name=l22 sig_type=std_logic lab=CT4}
C {devices/gnd.sym} 1620 -370 0 0 {name=l23 global=false lab=VGND}
C {devices/lab_pin.sym} 1460 -540 0 0 {name=l24 sig_type=std_logic lab=P1B}
C {devices/lab_pin.sym} 1460 -300 0 0 {name=l25 sig_type=std_logic lab=TC4}
C {devices/lab_wire.sym} 1820 -430 0 0 {name=l26 sig_type=std_logic lab=FT0}
C {devices/gnd.sym} 1860 -370 0 0 {name=l27 global=false lab=VGND}
C {devices/lab_pin.sym} 1700 -540 0 0 {name=l28 sig_type=std_logic lab=P1B}
C {devices/lab_pin.sym} 1700 -300 0 0 {name=l29 sig_type=std_logic lab=TF0}
C {devices/lab_wire.sym} 2060 -430 0 0 {name=l30 sig_type=std_logic lab=FT1}
C {devices/gnd.sym} 2100 -370 0 0 {name=l31 global=false lab=VGND}
C {devices/lab_pin.sym} 1940 -540 0 0 {name=l32 sig_type=std_logic lab=P1B}
C {devices/lab_pin.sym} 1940 -300 0 0 {name=l33 sig_type=std_logic lab=TF1}
C {devices/lab_wire.sym} 2300 -430 0 0 {name=l34 sig_type=std_logic lab=FT2}
C {devices/gnd.sym} 2340 -370 0 0 {name=l35 global=false lab=VGND}
C {devices/lab_pin.sym} 2180 -540 0 0 {name=l36 sig_type=std_logic lab=P1B}
C {devices/lab_pin.sym} 2180 -300 0 0 {name=l37 sig_type=std_logic lab=TF2}
C {devices/vdd.sym} 500 -600 0 0 {name=l38 global=false lab=VDPWR}
C {devices/lab_wire.sym} 200 -220 0 1 {name=l39 sig_type=std_logic lab=S}
C {devices/lab_pin.sym} 140 420 0 0 {name=l40 sig_type=std_logic lab=CHB}
C {devices/lab_pin.sym} 320 420 0 0 {name=l41 sig_type=std_logic lab=CH}
C {devices/lab_pin.sym} 500 420 0 0 {name=l42 sig_type=std_logic lab=CHB}
C {devices/lab_pin.sym} 680 420 0 0 {name=l43 sig_type=std_logic lab=CH}
C {devices/lab_wire.sym} 860 290 0 0 {name=l44 sig_type=std_logic lab=GP1}
C {devices/lab_wire.sym} 860 340 0 0 {name=l45 sig_type=std_logic lab=GP2}
C {devices/lab_wire.sym} 1060 230 0 0 {name=l46 sig_type=std_logic lab=TAIL}
C {devices/lab_wire.sym} 1380 135 0 0 {name=l47 sig_type=std_logic lab=P5S}
C {devices/lab_pin.sym} 1320 60 0 0 {name=l48 sig_type=std_logic lab=R1N}
C {devices/gnd.sym} 1000 750 0 0 {name=l49 global=false lab=VGND}
C {devices/gnd.sym} 1240 750 0 0 {name=l50 global=false lab=VGND}
C {devices/lab_pin.sym} 1360 580 0 0 {name=l51 sig_type=std_logic lab=CHB}
C {devices/lab_pin.sym} 1540 580 0 0 {name=l52 sig_type=std_logic lab=CH}
C {devices/lab_pin.sym} 1720 580 0 0 {name=l53 sig_type=std_logic lab=CH}
C {devices/lab_pin.sym} 1900 580 0 0 {name=l54 sig_type=std_logic lab=CHB}
C {devices/lab_wire.sym} 1300 440 0 0 {name=l55 sig_type=std_logic lab=N1}
C {devices/lab_wire.sym} 1300 470 0 0 {name=l56 sig_type=std_logic lab=N2}
C {devices/lab_wire.sym} 1180 660 0 1 {name=l57 sig_type=std_logic lab=NG}
C {devices/lab_wire.sym} 2060 660 0 0 {name=l58 sig_type=std_logic lab=N2X}
C {devices/vdd.sym} 2100 560 0 0 {name=l59 global=false lab=VDPWR}
C {devices/lab_wire.sym} 2200 500 0 1 {name=l60 sig_type=std_logic lab=NZ}
C {devices/lab_pin.sym} 2380 470 0 0 {name=l61 sig_type=std_logic lab=R1N}
C {devices/lab_wire.sym} 2440 420 0 1 {name=l62 sig_type=std_logic lab=CMB}
C {devices/lab_wire.sym} 2720 135 0 0 {name=l63 sig_type=std_logic lab=P7S}
C {devices/lab_pin.sym} 2660 60 0 0 {name=l64 sig_type=std_logic lab=R1N}
C {devices/lab_pin.sym} 2660 660 0 0 {name=l65 sig_type=std_logic lab=EN_N}
C {devices/gnd.sym} 2560 690 0 0 {name=l66 global=false lab=VGND}
C {devices/gnd.sym} 2720 690 0 0 {name=l67 global=false lab=VGND}
C {devices/lab_wire.sym} 2640 270 0 0 {name=l68 sig_type=std_logic lab=OUT}
C {devices/vdd.sym} 1100 0 0 0 {name=l69 global=false lab=VDPWR}
C {devices/lab_wire.sym} 1700 110 0 1 {name=l70 sig_type=std_logic lab=PB}
C {devices/lab_pin.sym} -160 740 0 0 {name=l71 sig_type=std_logic lab=EN_N}
C {devices/gnd.sym} -100 770 0 0 {name=l72 global=false lab=VGND}
C {devices/vdd.sym} 3080 290 0 0 {name=l73 global=false lab=VDPWR}
C {devices/gnd.sym} 3080 490 0 0 {name=l74 global=false lab=VGND}
C {devices/lab_wire.sym} 3120 400 0 1 {name=l75 sig_type=std_logic lab=CMPN}
C {devices/lab_wire.sym} 3290 400 0 1 {name=l76 sig_type=std_logic lab=CMP}
C {devices/lab_pin.sym} 3410 380 0 0 {name=l77 sig_type=std_logic lab=CLKGB}
C {devices/lab_pin.sym} 3410 420 0 0 {name=l78 sig_type=std_logic lab=EN}
C {devices/lab_wire.sym} 3640 380 0 1 {name=l79 sig_type=std_logic lab=Q}
C {devices/vdd.sym} 2880 -1200 0 0 {name=l80 global=false lab=VDPWR}
C {devices/lab_pin.sym} 3080 -1140 0 0 {name=l81 sig_type=std_logic lab=EN}
C {devices/lab_pin.sym} 3760 -1140 0 1 {name=l82 sig_type=std_logic lab=EN_N}
C {devices/lab_wire.sym} 3700 -1000 0 1 {name=l83 sig_type=std_logic lab=RR1}
C {devices/lab_wire.sym} 3700 -900 0 1 {name=l84 sig_type=std_logic lab=RR2}
C {devices/lab_wire.sym} 3700 -800 0 1 {name=l85 sig_type=std_logic lab=RR3}
C {devices/lab_wire.sym} 3700 -700 0 1 {name=l86 sig_type=std_logic lab=RR4}
C {devices/lab_wire.sym} 3700 -600 0 1 {name=l87 sig_type=std_logic lab=RR5}
C {devices/lab_wire.sym} 3700 -500 0 1 {name=l88 sig_type=std_logic lab=RR6}
C {devices/lab_wire.sym} 3700 -400 0 1 {name=l89 sig_type=std_logic lab=RR7}
C {devices/gnd.sym} 3680 -320 0 0 {name=l90 global=false lab=VGND}
C {devices/lab_wire.sym} 3540 -400 0 1 {name=l91 sig_type=std_logic lab=RR9}
C {devices/lab_wire.sym} 3540 -500 0 1 {name=l92 sig_type=std_logic lab=RR10}
C {devices/lab_wire.sym} 3540 -600 0 1 {name=l93 sig_type=std_logic lab=RR11}
C {devices/lab_wire.sym} 3540 -700 0 1 {name=l94 sig_type=std_logic lab=RR12}
C {devices/lab_wire.sym} 3540 -800 0 1 {name=l95 sig_type=std_logic lab=RR13}
C {devices/lab_wire.sym} 3540 -900 0 1 {name=l96 sig_type=std_logic lab=RR14}
C {devices/lab_wire.sym} 3540 -1000 0 1 {name=l97 sig_type=std_logic lab=RR15}
C {devices/gnd.sym} 3520 -320 0 0 {name=l98 global=false lab=VGND}
C {devices/lab_wire.sym} 3380 -1000 0 1 {name=l99 sig_type=std_logic lab=RR17}
C {devices/lab_wire.sym} 3380 -900 0 1 {name=l100 sig_type=std_logic lab=RR18}
C {devices/lab_wire.sym} 3380 -800 0 1 {name=l101 sig_type=std_logic lab=RR19}
C {devices/lab_wire.sym} 3380 -700 0 1 {name=l102 sig_type=std_logic lab=RR20}
C {devices/lab_wire.sym} 3380 -600 0 1 {name=l103 sig_type=std_logic lab=RR21}
C {devices/lab_wire.sym} 3380 -500 0 1 {name=l104 sig_type=std_logic lab=RR22}
C {devices/lab_wire.sym} 3380 -400 0 1 {name=l105 sig_type=std_logic lab=RR23}
C {devices/gnd.sym} 3360 -320 0 0 {name=l106 global=false lab=VGND}
C {devices/lab_wire.sym} 3700 -1092 0 1 {name=l107 sig_type=std_logic lab=RT}
C {devices/lab_wire.sym} 3620 -280 0 1 {name=l108 sig_type=std_logic lab=RR8}
C {devices/lab_wire.sym} 3460 -1100 0 1 {name=l109 sig_type=std_logic lab=RR16}
C {devices/lab_wire.sym} 2940 -800 0 1 {name=l110 sig_type=std_logic lab=PB}
C {devices/lab_wire.sym} 3220 -220 0 1 {name=l111 sig_type=std_logic lab=NB}
C {devices/lab_pin.sym} 3240 -160 0 0 {name=l112 sig_type=std_logic lab=EN_N}
C {devices/gnd.sym} 2940 -130 0 0 {name=l113 global=false lab=VGND}
C {devices/gnd.sym} 3100 -130 0 0 {name=l114 global=false lab=VGND}
C {devices/gnd.sym} 3300 -130 0 0 {name=l115 global=false lab=VGND}
C {devices/vdd.sym} 1220 1120 0 0 {name=l116 global=false lab=VDPWR}
C {devices/lab_pin.sym} 1280 1180 0 1 {name=l117 sig_type=std_logic lab=EN_N}
C {devices/lab_wire.sym} 1220 1228 0 1 {name=l118 sig_type=std_logic lab=DT}
C {devices/lab_wire.sym} 1220 1320 0 0 {name=l119 sig_type=std_logic lab=RD1}
C {devices/lab_wire.sym} 1220 1420 0 0 {name=l120 sig_type=std_logic lab=RD2}
C {devices/lab_wire.sym} 1220 1520 0 0 {name=l121 sig_type=std_logic lab=RD3}
C {devices/lab_wire.sym} 1220 1620 0 0 {name=l122 sig_type=std_logic lab=RD4}
C {devices/lab_wire.sym} 1220 1720 0 0 {name=l123 sig_type=std_logic lab=RD5}
C {devices/lab_wire.sym} 1220 1820 0 0 {name=l124 sig_type=std_logic lab=RD6}
C {devices/lab_wire.sym} 1220 1920 0 0 {name=l125 sig_type=std_logic lab=RD7}
C {devices/lab_wire.sym} 980 1320 0 0 {name=l126 sig_type=std_logic lab=RL1}
C {devices/lab_wire.sym} 980 1420 0 0 {name=l127 sig_type=std_logic lab=RL2}
C {devices/lab_wire.sym} 980 1520 0 0 {name=l128 sig_type=std_logic lab=RL3}
C {devices/lab_wire.sym} 880 1620 0 0 {name=l129 sig_type=std_logic lab=V12}
C {devices/lab_wire.sym} 980 1720 0 0 {name=l130 sig_type=std_logic lab=RL5}
C {devices/lab_wire.sym} 880 1820 0 0 {name=l131 sig_type=std_logic lab=V24}
C {devices/lab_wire.sym} 880 1920 0 0 {name=l132 sig_type=std_logic lab=V48}
C {devices/gnd.sym} 980 2020 0 0 {name=l133 global=false lab=VGND}
C {devices/gnd.sym} 1240 2020 0 0 {name=l134 global=false lab=VGND}
C {devices/lab_wire.sym} 1040 1220 0 1 {name=l135 sig_type=std_logic lab=V6}
C {devices/lab_pin.sym} 200 1250 0 0 {name=l136 sig_type=std_logic lab=SL0}
C {devices/lab_pin.sym} 360 1650 0 0 {name=l137 sig_type=std_logic lab=SL1}
C {devices/lab_pin.sym} 520 1850 0 0 {name=l138 sig_type=std_logic lab=SL2}
C {devices/lab_pin.sym} 680 1950 0 0 {name=l139 sig_type=std_logic lab=SL3}
C {devices/gnd.sym} 100 2080 0 0 {name=l140 global=false lab=VGND}
C {devices/vdd.sym} -20 1310 0 0 {name=l141 global=false lab=VDPWR}
C {devices/lab_wire.sym} 100 1100 1 1 {name=l142 sig_type=std_logic lab=VCM}
C {devices/lab_pin.sym} 1880 1400 0 1 {name=l143 sig_type=std_logic lab=EN_N}
C {devices/lab_wire.sym} 1900 1280 0 1 {name=l144 sig_type=std_logic lab=CLKG}
C {devices/lab_wire.sym} 2100 1560 0 1 {name=l145 sig_type=std_logic lab=CLKGB}
C {devices/lab_wire.sym} 2400 1380 0 0 {name=l146 sig_type=std_logic lab=D1}
C {devices/lab_wire.sym} 2400 1460 0 0 {name=l147 sig_type=std_logic lab=D2}
C {devices/lab_wire.sym} 2600 1300 0 0 {name=l148 sig_type=std_logic lab=P1}
C {devices/lab_wire.sym} 2700 1540 0 1 {name=l149 sig_type=std_logic lab=P2}
C {devices/lab_pin.sym} 2780 1300 0 1 {name=l150 sig_type=std_logic lab=P1B}
C {devices/lab_pin.sym} 2890 1440 0 0 {name=l151 sig_type=std_logic lab=EN}
C {devices/lab_pin.sym} 3180 1400 0 1 {name=l152 sig_type=std_logic lab=CH}
C {devices/lab_wire.sym} 2900 1500 0 0 {name=l153 sig_type=std_logic lab=CHB}
C {devices/lab_pin.sym} 3760 1280 0 1 {name=l154 sig_type=std_logic lab=TC0}
C {devices/lab_pin.sym} 3760 1380 0 1 {name=l155 sig_type=std_logic lab=TC1}
C {devices/lab_pin.sym} 3760 1480 0 1 {name=l156 sig_type=std_logic lab=TC2}
C {devices/lab_pin.sym} 3760 1580 0 1 {name=l157 sig_type=std_logic lab=TC3}
C {devices/lab_pin.sym} 3760 1680 0 1 {name=l158 sig_type=std_logic lab=TC4}
C {devices/lab_pin.sym} 3580 1800 0 0 {name=l159 sig_type=std_logic lab=Q}
C {devices/lab_pin.sym} 3840 1780 0 1 {name=l160 sig_type=std_logic lab=TF0}
C {devices/lab_pin.sym} 4120 1880 0 1 {name=l161 sig_type=std_logic lab=TF1}
C {devices/lab_pin.sym} 4120 2000 0 1 {name=l162 sig_type=std_logic lab=TF2}
C {devices/lab_pin.sym} 2440 2020 0 1 {name=l163 sig_type=std_logic lab=SL0}
C {devices/lab_pin.sym} 2440 2140 0 1 {name=l164 sig_type=std_logic lab=SL1}
C {devices/lab_pin.sym} 2440 2260 0 1 {name=l165 sig_type=std_logic lab=SL2}
C {devices/lab_pin.sym} 2440 2380 0 1 {name=l166 sig_type=std_logic lab=SL3}
C {devices/lab_wire.sym} 2120 1965 1 1 {name=l167 sig_type=std_logic lab=R1N}
C {devices/lab_wire.sym} 2040 1965 1 1 {name=l168 sig_type=std_logic lab=R0N}
C {devices/title.sym} -200 2500 0 0 {name=l0 author="Mikro Design"}
