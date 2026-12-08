v {xschem version=3.4.6 file_version=1.2}
G {}
K {}
V {}
S {}
E {}
P 4 5 590 -690 790 -690 790 -440 590 -440 590 -690 {dash=8}
P 4 5 830 -690 1030 -690 1030 -440 830 -440 830 -690 {dash=8}
P 4 5 1060 -360 1270 -360 1270 -220 1060 -220 1060 -360 {dash=8}
T {Series resistor} 590 -714 0 0 0.25 0.25 {}
T {Clamp diodes} 830 -714 0 0 0.25 0.25 {}
T {Substrate tie} 1060 -384 0 0 0.25 0.25 {}
T {-) sg13cmos5l_SecondaryProtection: second ESD stage between pad and core: a series resistor and two clamp diodes, to plus and to the substrate.
-) minus ties the substrate.} 240 -140 0 0 0.5 0.5 {}
N 280 -700 640 -700 {lab=pad}
N 640 -700 640 -670 {lab=pad}
N 640 -610 640 -580 {lab=core}
N 640 -580 930 -580 {lab=core}
N 930 -840 930 -660 {lab=plus}
N 930 -600 930 -580 {lab=core}
N 930 -580 930 -560 {lab=core}
N 930 -500 930 -480 {lab=sub!}
N 930 -580 1170 -580 {lab=core}
N 1170 -400 1170 -340 {lab=minus}
N 1170 -280 1170 -260 {lab=sub!}
N 280 -840 930 -840 {lab=plus}
N 280 -400 1170 -400 {lab=minus}
C {devices/iopin.sym} 1170 -580 0 0 {name=p2 lab=core}
C {devices/iopin.sym} 280 -400 2 0 {name=p4 lab=minus}
C {devices/iopin.sym} 280 -700 2 0 {name=p1 lab=pad}
C {devices/iopin.sym} 280 -840 2 0 {name=p3 lab=plus}
C {rppd.sym} 640 -640 0 0 {name=R0 body=sub! model=rppd w=1e-6 l=2e-6 m=1 b=0 mm_ok=1}
C {dpantenna.sym} 930 -630 0 0 {name=D0 model=dpantenna l=4.98u w=0.64u}
C {dantenna.sym} 930 -530 0 0 {name=D1 model=dantenna l=3.1u w=0.64u}
C {devices/lab_pin.sym} 930 -480 0 0 {name=l1 sig_type=std_logic lab=sub!}
C {ptap1.sym} 1170 -310 0 0 {name=R1 model=ptap1 w=3.005e-6 l=3.005e-6}
C {devices/lab_pin.sym} 1170 -260 0 0 {name=l2 sig_type=std_logic lab=sub!}
C {devices/title.sym} 160 0 0 0 {name=l0 author="IHP PDK AUTHORS"}
