v {xschem version=3.4.6 file_version=1.2}
G {}
K {}
V {}
S {}
E {}
P 4 5 470 -690 670 -690 670 -430 470 -430 470 -690 {dash=8}
P 4 5 710 -690 960 -690 960 -430 710 -430 710 -690 {dash=8}
P 4 5 940 -360 1150 -360 1150 -220 940 -220 940 -360 {dash=8}
T {Antenna diode} 470 -714 0 0 0.25 0.25 {}
T {Clamp NMOS} 710 -714 0 0 0.25 0.25 {}
T {Substrate tie} 940 -384 0 0 0.25 0.25 {}
T {-) sg13cmos5l_Clamp_N43N43D4R: N side of the output driver, 172 NMOS in parallel (N0[1:172]) from pad to iovss.
-) The antenna diode on gate comes from the substrate.} 240 -140 0 0 0.5 0.5 {}
N 810 -640 890 -640 {lab=sub!}
N 810 -610 810 -400 {lab=iovss}
N 810 -760 810 -670 {lab=pad}
N 810 -760 1050 -760 {lab=pad}
N 580 -640 580 -550 {lab=gate}
N 580 -490 580 -470 {lab=sub!}
N 280 -640 580 -640 {lab=gate}
N 580 -640 770 -640 {lab=gate}
N 1050 -400 1050 -340 {lab=iovss}
N 1050 -280 1050 -260 {lab=sub!}
N 280 -400 810 -400 {lab=iovss}
N 810 -400 1050 -400 {lab=iovss}
C {devices/ipin.sym} 280 -640 0 0 {name=p2 lab=gate}
C {devices/iopin.sym} 280 -400 2 0 {name=p3 lab=iovss}
C {devices/iopin.sym} 1050 -760 0 0 {name=p1 lab=pad}
C {sg13_hv_nmos.sym} 790 -640 0 0 {name=N0[1:172] model=sg13_hv_nmos w=4.4u l=0.6u ng=1 m=1 mm_ok=1}
C {devices/lab_pin.sym} 890 -640 0 1 {name=l1 sig_type=std_logic lab=sub!}
C {dantenna.sym} 580 -520 0 0 {name=D0 model=dantenna l=0.48u w=0.48u}
C {devices/lab_pin.sym} 580 -470 0 0 {name=l2 sig_type=std_logic lab=sub!}
C {ptap1.sym} 1050 -310 0 0 {name=R0 model=ptap1 w=8.1e-6 l=8.1e-6}
C {devices/lab_pin.sym} 1050 -260 0 0 {name=l3 sig_type=std_logic lab=sub!}
C {devices/title.sym} 160 0 0 0 {name=l0 author="IHP PDK AUTHORS"}
