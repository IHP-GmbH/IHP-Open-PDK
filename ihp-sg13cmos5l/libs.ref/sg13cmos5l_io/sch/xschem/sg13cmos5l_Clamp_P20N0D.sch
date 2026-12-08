v {xschem version=3.4.7 file_version=1.2}
G {}
K {}
V {}
S {}
E {}
P 4 5 400 -750 630 -750 630 -630 400 -630 400 -750 {dash=8}
P 4 5 670 -750 1120 -750 1120 -630 670 -630 670 -750 {dash=8}
P 4 5 1140 -370 1310 -370 1310 -230 1140 -230 1140 -370 {dash=8}
T {Gate tie, off} 400 -774 0 0 0.25 0.25 {}
T {Clamp PMOS} 670 -774 0 0 0.25 0.25 {}
T {Substrate tie} 1140 -394 0 0 0.25 0.25 {}
T {-) sg13cmos5l_Clamp_P20N0D: PMOS clamp from iovdd to pad, always off: the gates sit on iovdd through the resistor.
-) It adds ESD robustness to pad without driving it. iovss only ties the substrate.} 240 -140 0 0 0.5 0.5 {}
N 790 -680 870 -680 {lab=iovdd}
N 870 -820 870 -680 {lab=iovdd}
N 790 -820 790 -710 {lab=iovdd}
N 790 -650 790 -580 {lab=pad}
N 730 -680 750 -680 {lab=#net1}
N 730 -680 730 -480 {lab=#net1}
N 1010 -680 1090 -680 {lab=iovdd}
N 1090 -820 1090 -680 {lab=iovdd}
N 1010 -820 1010 -710 {lab=iovdd}
N 1010 -650 1010 -580 {lab=pad}
N 950 -680 970 -680 {lab=#net1}
N 950 -680 950 -480 {lab=#net1}
N 790 -580 1010 -580 {lab=pad}
N 1010 -580 1210 -580 {lab=pad}
N 580 -820 580 -710 {lab=iovdd}
N 580 -650 580 -480 {lab=#net1}
N 580 -480 730 -480 {lab=#net1}
N 730 -480 950 -480 {lab=#net1}
N 1210 -380 1210 -350 {lab=iovss}
N 1210 -290 1210 -270 {lab=sub!}
N 280 -820 580 -820 {lab=iovdd}
N 580 -820 790 -820 {lab=iovdd}
N 790 -820 870 -820 {lab=iovdd}
N 870 -820 1010 -820 {lab=iovdd}
N 1010 -820 1090 -820 {lab=iovdd}
N 280 -380 1210 -380 {lab=iovss}
C {devices/iopin.sym} 280 -820 2 0 {name=p2 lab=iovdd}
C {devices/iopin.sym} 280 -380 2 0 {name=p3 lab=iovss}
C {devices/iopin.sym} 1210 -580 0 0 {name=p1 lab=pad}
C {sg13_hv_pmos.sym} 770 -680 0 0 {name=P0 model=sg13_hv_pmos w=133.2u l=0.6u ng=20 m=1 mm_ok=1}
C {sg13_hv_pmos.sym} 990 -680 0 0 {name=P1 model=sg13_hv_pmos w=133.2u l=0.6u ng=20 m=1 mm_ok=1}
C {rppd.sym} 580 -680 2 0 {name=R0 body=iovdd model=rppd w=0.5e-6 l=12.9e-6 m=1 b=0 mm_ok=1}
C {ptap1.sym} 1210 -320 0 0 {name=R1 model=ptap1 w=8.185e-6 l=8.185e-6}
C {devices/lab_pin.sym} 1210 -270 0 0 {name=l1 sig_type=std_logic lab=sub!}
C {devices/title.sym} 160 0 0 0 {name=l0 author="IHP PDK AUTHORS"}
