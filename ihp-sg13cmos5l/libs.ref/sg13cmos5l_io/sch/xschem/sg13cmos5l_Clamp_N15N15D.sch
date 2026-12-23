v {xschem version=3.4.6 file_version=1.2}
G {}
K {}
V {}
S {}
E {}
P 4 5 470 -690 670 -690 670 -430 470 -430 470 -690 {dash=8}
P 4 5 710 -690 950 -690 950 -430 710 -430 710 -690 {dash=8}
P 4 5 930 -360 1140 -360 1140 -220 930 -220 930 -360 {dash=8}
T {Antenna diode} 470 -714 0 0 0.25 0.25 {}
T {Clamp NMOS} 710 -714 0 0 0.25 0.25 {}
T {Substrate tie} 930 -384 0 0 0.25 0.25 {}
T {-) sg13cmos5l_Clamp_N15N15D: N side of the output driver, one NMOS from pad to iovss.
-) The antenna diode on gate comes from the substrate.} 240 -140 0 0 0.5 0.5 {}
N 800 -640 880 -640 {lab=sub!}
N 800 -610 800 -400 {lab=iovss}
N 800 -760 800 -670 {lab=pad}
N 800 -760 1040 -760 {lab=pad}
N 580 -640 580 -550 {lab=gate}
N 580 -490 580 -470 {lab=sub!}
N 280 -640 580 -640 {lab=gate}
N 580 -640 760 -640 {lab=gate}
N 1040 -400 1040 -340 {lab=iovss}
N 1040 -280 1040 -260 {lab=sub!}
N 280 -400 800 -400 {lab=iovss}
N 800 -400 1040 -400 {lab=iovss}
C {devices/ipin.sym} 280 -640 0 0 {name=p2 lab=gate}
C {devices/iopin.sym} 280 -400 2 0 {name=p3 lab=iovss}
C {devices/iopin.sym} 1040 -760 0 0 {name=p1 lab=pad}
C {sg13_hv_nmos.sym} 780 -640 0 0 {name=N0 model=sg13_hv_nmos w=66u l=0.6u ng=15 m=1 mm_ok=1}
C {devices/lab_pin.sym} 880 -640 0 1 {name=l1 sig_type=std_logic lab=sub!}
C {dantenna.sym} 580 -520 0 0 {name=D0 model=dantenna l=0.78u w=0.78u}
C {devices/lab_pin.sym} 580 -470 0 0 {name=l2 sig_type=std_logic lab=sub!}
C {ptap1.sym} 1040 -310 0 0 {name=R0 model=ptap1 w=7.47e-6 l=7.47e-6}
C {devices/lab_pin.sym} 1040 -260 0 0 {name=l3 sig_type=std_logic lab=sub!}
C {devices/title.sym} 160 0 0 0 {name=l0 author="IHP PDK AUTHORS"}
