v {xschem version=3.4.6 file_version=1.2}
G {}
K {}
V {}
S {}
E {}
P 4 5 400 -690 630 -690 630 -470 400 -470 400 -690 {dash=8}
P 4 5 670 -690 910 -690 910 -470 670 -470 670 -690 {dash=8}
P 4 5 890 -360 1100 -360 1100 -220 890 -220 890 -360 {dash=8}
T {Gate tie, off} 400 -714 0 0 0.25 0.25 {}
T {Clamp NMOS} 670 -714 0 0 0.25 0.25 {}
T {Substrate tie} 890 -384 0 0 0.25 0.25 {}
T {-) sg13cmos5l_Clamp_N20N0D: NMOS clamp from pad to iovss, always off: the gate sits on iovss through the resistor.
-) It adds ESD robustness to pad without driving it.} 240 -140 0 0 0.5 0.5 {}
N 760 -640 840 -640 {lab=sub!}
N 760 -610 760 -400 {lab=iovss}
N 760 -760 760 -670 {lab=pad}
N 760 -760 1000 -760 {lab=pad}
N 580 -490 580 -400 {lab=iovss}
N 580 -640 580 -550 {lab=#net1}
N 580 -640 720 -640 {lab=#net1}
N 1000 -400 1000 -340 {lab=iovss}
N 1000 -280 1000 -260 {lab=sub!}
N 280 -400 580 -400 {lab=iovss}
N 580 -400 760 -400 {lab=iovss}
N 760 -400 1000 -400 {lab=iovss}
C {devices/iopin.sym} 280 -400 2 0 {name=p2 lab=iovss}
C {devices/iopin.sym} 1000 -760 0 0 {name=p1 lab=pad}
C {sg13_hv_nmos.sym} 740 -640 0 0 {name=N0 model=sg13_hv_nmos w=88u l=0.6u ng=20 m=1 mm_ok=1}
C {devices/lab_pin.sym} 840 -640 0 1 {name=l1 sig_type=std_logic lab=sub!}
C {rppd.sym} 580 -520 2 0 {name=R0 body=sub! model=rppd w=0.5e-6 l=3.54e-6 m=1 b=0 mm_ok=1}
C {ptap1.sym} 1000 -310 0 0 {name=R1 model=ptap1 w=7.47e-6 l=7.47e-6}
C {devices/lab_pin.sym} 1000 -260 0 0 {name=l2 sig_type=std_logic lab=sub!}
C {devices/title.sym} 160 0 0 0 {name=l0 author="IHP PDK AUTHORS"}
