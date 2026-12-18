v {xschem version=3.4.7 file_version=1.2}
G {}
K {}
V {}
S {}
E {}
P 4 5 680 -1010 1130 -1010 1130 -530 680 -530 680 -1010 {dash=8}
P 4 5 1110 -320 1320 -320 1320 -180 1110 -180 1110 -320 {dash=8}
T {NOR} 680 -1034 0 0 0.25 0.25 {}
T {Substrate tie} 1110 -344 0 0 0.25 0.25 {}
T {-) sg13cmos5l_io_nor2_x1: two-input NOR of the IO logic in the vdd domain, nq = not (i0 or i1).} 220 -100 0 0 0.5 0.5 {}
N 980 -960 1060 -960 {lab=vdd}
N 1060 -1060 1060 -960 {lab=vdd}
N 980 -800 1060 -800 {lab=vdd}
N 740 -580 820 -580 {lab=sub!}
N 980 -580 1060 -580 {lab=sub!}
N 980 -1060 980 -990 {lab=vdd}
N 980 -930 980 -830 {lab=#net1}
N 980 -770 980 -680 {lab=nq}
N 980 -680 980 -610 {lab=nq}
N 740 -680 740 -610 {lab=nq}
N 740 -680 980 -680 {lab=nq}
N 740 -550 740 -360 {lab=vss}
N 980 -550 980 -360 {lab=vss}
N 980 -680 1220 -680 {lab=nq}
N 900 -580 940 -580 {lab=i1}
N 900 -800 940 -800 {lab=i1}
N 900 -800 900 -700 {lab=i1}
N 900 -700 900 -580 {lab=i1}
N 660 -580 700 -580 {lab=i0}
N 660 -960 940 -960 {lab=i0}
N 660 -960 660 -780 {lab=i0}
N 660 -780 660 -580 {lab=i0}
N 260 -780 660 -780 {lab=i0}
N 260 -700 900 -700 {lab=i1}
N 1220 -360 1220 -300 {lab=vss}
N 1220 -240 1220 -220 {lab=sub!}
N 260 -1060 980 -1060 {lab=vdd}
N 980 -1060 1060 -1060 {lab=vdd}
N 260 -360 740 -360 {lab=vss}
N 740 -360 980 -360 {lab=vss}
N 980 -360 1220 -360 {lab=vss}
C {devices/opin.sym} 1220 -680 0 0 {name=p1 lab=nq}
C {devices/ipin.sym} 260 -780 0 0 {name=p2 lab=i0}
C {devices/ipin.sym} 260 -700 0 0 {name=p3 lab=i1}
C {devices/iopin.sym} 260 -1060 2 0 {name=p4 lab=vdd}
C {devices/iopin.sym} 260 -360 2 0 {name=p5 lab=vss}
C {sg13_lv_pmos.sym} 960 -960 0 0 {name=P0 model=sg13_lv_pmos w=4.41u l=0.13u ng=1 m=1 mm_ok=1}
C {sg13_lv_pmos.sym} 960 -800 0 0 {name=P1 model=sg13_lv_pmos w=4.41u l=0.13u ng=1 m=1 mm_ok=1}
C {devices/lab_pin.sym} 1060 -800 0 1 {name=l1 sig_type=std_logic lab=vdd}
C {sg13_lv_nmos.sym} 720 -580 0 0 {name=N0 model=sg13_lv_nmos w=3.93u l=0.13u ng=1 m=1 mm_ok=1}
C {devices/lab_pin.sym} 820 -580 0 1 {name=l2 sig_type=std_logic lab=sub!}
C {sg13_lv_nmos.sym} 960 -580 0 0 {name=N1 model=sg13_lv_nmos w=3.93u l=0.13u ng=1 m=1 mm_ok=1}
C {devices/lab_pin.sym} 1060 -580 0 1 {name=l3 sig_type=std_logic lab=sub!}
C {ptap1.sym} 1220 -270 0 0 {name=R0 model=ptap1 w=0.81e-6 l=0.81e-6}
C {devices/lab_pin.sym} 1220 -220 0 0 {name=l4 sig_type=std_logic lab=sub!}
C {devices/title.sym} 160 0 0 0 {name=l0 author="IHP PDK AUTHORS"}
