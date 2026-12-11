v {xschem version=3.4.6 file_version=1.2}
G {}
K {}
V {}
S {}
E {}
P 4 5 470 -730 680 -730 680 -630 470 -630 470 -730 {dash=8}
P 4 5 720 -730 1170 -730 1170 -630 720 -630 720 -730 {dash=8}
P 4 5 1190 -370 1360 -370 1360 -230 1190 -230 1190 -370 {dash=8}
T {Antenna diode} 470 -754 0 0 0.25 0.25 {}
T {Clamp PMOS} 720 -754 0 0 0.25 0.25 {}
T {Substrate tie} 1190 -224 0 0 0.25 0.25 {}
T {-) sg13cmos5l_Clamp_P15N15D: P side of the output driver, PMOS in parallel from iovdd to pad.
-) The antenna diode on gate goes to iovdd. iovss only ties the substrate.} 240 -140 0 0 0.5 0.5 {}
N 840 -680 920 -680 {lab=iovdd}
N 920 -820 920 -680 {lab=iovdd}
N 840 -820 840 -710 {lab=iovdd}
N 840 -650 840 -580 {lab=pad}
N 780 -680 800 -680 {lab=gate}
N 780 -680 780 -480 {lab=gate}
N 1060 -680 1140 -680 {lab=iovdd}
N 1140 -820 1140 -680 {lab=iovdd}
N 1060 -820 1060 -710 {lab=iovdd}
N 1060 -650 1060 -580 {lab=pad}
N 1000 -680 1020 -680 {lab=gate}
N 1000 -680 1000 -480 {lab=gate}
N 840 -580 1060 -580 {lab=pad}
N 1060 -580 1260 -580 {lab=pad}
N 580 -820 580 -710 {lab=iovdd}
N 580 -650 580 -480 {lab=gate}
N 280 -480 580 -480 {lab=gate}
N 580 -480 780 -480 {lab=gate}
N 780 -480 1000 -480 {lab=gate}
N 1260 -380 1260 -350 {lab=iovss}
N 1260 -290 1260 -270 {lab=sub!}
N 280 -820 580 -820 {lab=iovdd}
N 580 -820 840 -820 {lab=iovdd}
N 840 -820 920 -820 {lab=iovdd}
N 920 -820 1060 -820 {lab=iovdd}
N 1060 -820 1140 -820 {lab=iovdd}
N 280 -380 1260 -380 {lab=iovss}
C {devices/ipin.sym} 280 -480 0 0 {name=p2 lab=gate}
C {devices/iopin.sym} 280 -820 2 0 {name=p3 lab=iovdd}
C {devices/iopin.sym} 280 -380 2 0 {name=p4 lab=iovss}
C {devices/iopin.sym} 1260 -580 0 0 {name=p1 lab=pad}
C {sg13_hv_pmos.sym} 820 -680 0 0 {name=P0 model=sg13_hv_pmos w=99.9u l=0.6u ng=15 m=1 mm_ok=1}
C {sg13_hv_pmos.sym} 1040 -680 0 0 {name=P1 model=sg13_hv_pmos w=99.9u l=0.6u ng=15 m=1 mm_ok=1}
C {dpantenna.sym} 580 -680 0 0 {name=D0 model=dpantenna l=0.78u w=0.78u}
C {ptap1.sym} 1260 -320 0 0 {name=R0 model=ptap1 w=8.185e-6 l=8.185e-6}
C {devices/lab_pin.sym} 1260 -270 0 0 {name=l1 sig_type=std_logic lab=sub!}
C {devices/title.sym} 160 0 0 0 {name=l0 author="IHP PDK AUTHORS"}
