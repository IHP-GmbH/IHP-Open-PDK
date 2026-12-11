v {xschem version=3.4.6 file_version=1.2}
G {}
K {}
V {}
S {}
E {}
P 4 5 670 -670 890 -670 890 -410 670 -410 670 -670 {dash=8}
P 4 5 870 -320 1080 -320 1080 -180 870 -180 870 -320 {dash=8}
T {Inverter} 670 -694 0 0 0.25 0.25 {}
T {Substrate tie} 870 -344 0 0 0.25 0.25 {}
T {-) sg13cmos5l_io_inv_x1: inverter of the IO logic in the vdd domain, nq is the inverse of i.} 220 -100 0 0 0.5 0.5 {}
N 740 -620 820 -620 {lab=vdd}
N 820 -760 820 -620 {lab=vdd}
N 740 -460 820 -460 {lab=sub!}
N 740 -760 740 -650 {lab=vdd}
N 740 -430 740 -360 {lab=vss}
N 740 -590 740 -540 {lab=nq}
N 740 -540 740 -490 {lab=nq}
N 740 -540 980 -540 {lab=nq}
N 660 -620 700 -620 {lab=i}
N 660 -620 660 -540 {lab=i}
N 660 -540 660 -460 {lab=i}
N 660 -460 700 -460 {lab=i}
N 260 -540 660 -540 {lab=i}
N 980 -360 980 -300 {lab=vss}
N 980 -240 980 -220 {lab=sub!}
N 260 -760 740 -760 {lab=vdd}
N 740 -760 820 -760 {lab=vdd}
N 260 -360 740 -360 {lab=vss}
N 740 -360 980 -360 {lab=vss}
C {devices/opin.sym} 980 -540 0 0 {name=p1 lab=nq}
C {devices/ipin.sym} 260 -540 0 0 {name=p2 lab=i}
C {devices/iopin.sym} 260 -760 2 0 {name=p3 lab=vdd}
C {devices/iopin.sym} 260 -360 2 0 {name=p4 lab=vss}
C {sg13_lv_pmos.sym} 720 -620 0 0 {name=P0 model=sg13_lv_pmos w=4.41u l=0.13u ng=1 m=1 mm_ok=1}
C {sg13_lv_nmos.sym} 720 -460 0 0 {name=N0 model=sg13_lv_nmos w=3.93u l=0.13u ng=1 m=1 mm_ok=1}
C {devices/lab_pin.sym} 820 -460 0 1 {name=l1 sig_type=std_logic lab=sub!}
C {ptap1.sym} 980 -270 0 0 {name=R0 model=ptap1 w=0.79e-6 l=0.79e-6}
C {devices/lab_pin.sym} 980 -220 0 0 {name=l2 sig_type=std_logic lab=sub!}
C {devices/title.sym} 160 0 0 0 {name=l0 author="IHP PDK AUTHORS"}
