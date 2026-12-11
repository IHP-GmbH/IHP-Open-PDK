v {xschem version=3.4.6 file_version=1.2}
G {}
K {}
V {}
S {}
E {}
P 4 5 680 -950 1130 -950 1130 -470 680 -470 680 -950 {dash=8}
P 4 5 1110 -320 1320 -320 1320 -180 1110 -180 1110 -320 {dash=8}
T {NAND} 680 -974 0 0 0.25 0.25 {}
T {Substrate tie} 1110 -344 0 0 0.25 0.25 {}
T {-) sg13cmos5l_io_nand2_x1: two-input NAND of the IO logic in the vdd domain, nq = not (i0 and i1).} 220 -100 0 0 0.5 0.5 {}
N 740 -900 820 -900 {lab=vdd}
N 820 -1060 820 -900 {lab=vdd}
N 980 -900 1060 -900 {lab=vdd}
N 1060 -1060 1060 -900 {lab=vdd}
N 980 -700 1060 -700 {lab=sub!}
N 980 -520 1060 -520 {lab=sub!}
N 740 -1060 740 -930 {lab=vdd}
N 980 -1060 980 -930 {lab=vdd}
N 740 -870 740 -800 {lab=nq}
N 740 -800 980 -800 {lab=nq}
N 980 -870 980 -800 {lab=nq}
N 980 -800 980 -730 {lab=nq}
N 980 -670 980 -550 {lab=#net1}
N 980 -490 980 -360 {lab=vss}
N 980 -800 1220 -800 {lab=nq}
N 900 -900 940 -900 {lab=i1}
N 900 -700 940 -700 {lab=i1}
N 900 -900 900 -760 {lab=i1}
N 900 -760 900 -700 {lab=i1}
N 660 -900 700 -900 {lab=i0}
N 660 -520 940 -520 {lab=i0}
N 660 -900 660 -680 {lab=i0}
N 660 -680 660 -520 {lab=i0}
N 260 -680 660 -680 {lab=i0}
N 260 -760 900 -760 {lab=i1}
N 1220 -360 1220 -300 {lab=vss}
N 1220 -240 1220 -220 {lab=sub!}
N 260 -1060 740 -1060 {lab=vdd}
N 740 -1060 820 -1060 {lab=vdd}
N 820 -1060 980 -1060 {lab=vdd}
N 980 -1060 1060 -1060 {lab=vdd}
N 260 -360 980 -360 {lab=vss}
N 980 -360 1220 -360 {lab=vss}
C {devices/opin.sym} 1220 -800 0 0 {name=p1 lab=nq}
C {devices/ipin.sym} 260 -680 0 0 {name=p2 lab=i0}
C {devices/ipin.sym} 260 -760 0 0 {name=p3 lab=i1}
C {devices/iopin.sym} 260 -1060 2 0 {name=p4 lab=vdd}
C {devices/iopin.sym} 260 -360 2 0 {name=p5 lab=vss}
C {sg13_lv_pmos.sym} 720 -900 0 0 {name=P0 model=sg13_lv_pmos w=4.41u l=0.13u ng=1 m=1 mm_ok=1}
C {sg13_lv_pmos.sym} 960 -900 0 0 {name=P1 model=sg13_lv_pmos w=4.41u l=0.13u ng=1 m=1 mm_ok=1}
C {sg13_lv_nmos.sym} 960 -700 0 0 {name=N0 model=sg13_lv_nmos w=3.93u l=0.13u ng=1 m=1 mm_ok=1}
C {devices/lab_pin.sym} 1060 -700 0 1 {name=l1 sig_type=std_logic lab=sub!}
C {sg13_lv_nmos.sym} 960 -520 0 0 {name=N1 model=sg13_lv_nmos w=3.93u l=0.13u ng=1 m=1 mm_ok=1}
C {devices/lab_pin.sym} 1060 -520 0 1 {name=l2 sig_type=std_logic lab=sub!}
C {ptap1.sym} 1220 -270 0 0 {name=R0 model=ptap1 w=0.81e-6 l=0.81e-6}
C {devices/lab_pin.sym} 1220 -220 0 0 {name=l3 sig_type=std_logic lab=sub!}
C {devices/title.sym} 160 0 0 0 {name=l0 author="IHP PDK AUTHORS"}
