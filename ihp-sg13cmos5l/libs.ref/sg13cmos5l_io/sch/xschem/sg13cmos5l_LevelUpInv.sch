v {xschem version=3.4.7 file_version=1.2}
G {}
K {}
V {}
S {}
E {}
P 4 5 500 -890 810 -890 810 -550 500 -550 500 -890 {dash=8}
P 4 5 850 -890 1450 -890 1450 -550 850 -550 850 -890 {dash=8}
P 4 5 1490 -890 1820 -890 1820 -550 1490 -550 1490 -890 {dash=8}
P 4 5 1780 -360 1990 -360 1990 -220 1780 -220 1780 -360 {dash=8}
T {Input inverter, vdd} 500 -914 0 0 0.25 0.25 {}
T {Level shifter} 850 -914 0 0 0.25 0.25 {}
T {Output inverter, iovdd} 1490 -914 0 0 0.25 0.25 {}
T {Substrate tie} 1780 -384 0 0 0.25 0.25 {}
T {-) sg13cmos5l_LevelUpInv: level shifter from the vdd to the iovdd domain, o = not i.
-) The input inverter drives the two pull-downs with i and ib, the cross-coupled PMOS pair latches, the output inverter buffers it.} 240 -140 0 0 0.5 0.5 {}
N 660 -840 740 -840 {lab=vdd}
N 740 -1020 740 -840 {lab=vdd}
N 660 -600 740 -600 {lab=sub!}
N 660 -810 660 -720 {lab=ib}
N 660 -720 660 -630 {lab=ib}
N 600 -840 620 -840 {lab=i}
N 600 -840 600 -720 {lab=i}
N 600 -720 600 -600 {lab=i}
N 600 -600 620 -600 {lab=i}
N 660 -1020 660 -870 {lab=vdd}
N 660 -570 660 -400 {lab=vss}
N 280 -720 600 -720 {lab=i}
N 660 -720 740 -720 {lab=ib}
N 940 -840 1020 -840 {lab=iovdd}
N 1340 -840 1420 -840 {lab=iovdd}
N 1420 -1060 1420 -840 {lab=iovdd}
N 1020 -600 1100 -600 {lab=sub!}
N 1260 -600 1340 -600 {lab=sub!}
N 1020 -1060 1020 -870 {lab=iovdd}
N 1340 -1060 1340 -870 {lab=iovdd}
N 1020 -570 1020 -400 {lab=vss}
N 1340 -570 1340 -400 {lab=vss}
N 1020 -810 1020 -760 {lab=#net1}
N 1020 -760 1020 -630 {lab=#net1}
N 1340 -810 1340 -720 {lab=#net2}
N 1340 -720 1340 -680 {lab=#net2}
N 1340 -680 1340 -630 {lab=#net2}
N 1020 -760 1260 -760 {lab=#net1}
N 1260 -840 1260 -760 {lab=#net1}
N 1260 -840 1300 -840 {lab=#net1}
N 1100 -720 1340 -720 {lab=#net2}
N 1100 -840 1100 -720 {lab=#net2}
N 1060 -840 1100 -840 {lab=#net2}
N 960 -600 980 -600 {lab=i}
N 1380 -600 1400 -600 {lab=ib}
N 1670 -840 1750 -840 {lab=iovdd}
N 1750 -1060 1750 -840 {lab=iovdd}
N 1670 -600 1750 -600 {lab=sub!}
N 1670 -810 1670 -720 {lab=o}
N 1670 -720 1670 -630 {lab=o}
N 1610 -840 1630 -840 {lab=#net2}
N 1610 -680 1610 -600 {lab=#net2}
N 1610 -600 1630 -600 {lab=#net2}
N 1670 -1060 1670 -870 {lab=iovdd}
N 1670 -570 1670 -400 {lab=vss}
N 1340 -680 1610 -680 {lab=#net2}
N 1670 -720 1890 -720 {lab=o}
N 1890 -400 1890 -340 {lab=vss}
N 1890 -280 1890 -260 {lab=sub!}
N 280 -1060 1020 -1060 {lab=iovdd}
N 1020 -1060 1340 -1060 {lab=iovdd}
N 1340 -1060 1420 -1060 {lab=iovdd}
N 1420 -1060 1670 -1060 {lab=iovdd}
N 1670 -1060 1750 -1060 {lab=iovdd}
N 280 -1020 660 -1020 {lab=vdd}
N 660 -1020 740 -1020 {lab=vdd}
N 280 -400 660 -400 {lab=vss}
N 660 -400 1020 -400 {lab=vss}
N 1020 -400 1340 -400 {lab=vss}
N 1340 -400 1670 -400 {lab=vss}
N 1670 -400 1890 -400 {lab=vss}
N 1610 -840 1610 -680 {lab=#net2}
C {devices/opin.sym} 1890 -720 0 0 {name=p2 lab=o}
C {devices/ipin.sym} 280 -720 0 0 {name=p1 lab=i}
C {devices/iopin.sym} 280 -1060 2 0 {name=p3 lab=iovdd}
C {devices/iopin.sym} 280 -1020 2 0 {name=p4 lab=vdd}
C {devices/iopin.sym} 280 -400 2 0 {name=p5 lab=vss}
C {sg13_lv_pmos.sym} 640 -840 0 0 {name=P3 model=sg13_lv_pmos w=4.75u l=0.13u ng=1 m=1 mm_ok=1}
C {sg13_lv_nmos.sym} 640 -600 0 0 {name=N1 model=sg13_lv_nmos w=2.75u l=0.13u ng=1 m=1 mm_ok=1}
C {devices/lab_pin.sym} 740 -600 0 1 {name=l1 sig_type=std_logic lab=sub!}
C {devices/lab_pin.sym} 740 -720 0 1 {name=l2 sig_type=std_logic lab=ib}
C {sg13_hv_pmos.sym} 1040 -840 0 1 {name=P1 model=sg13_hv_pmos w=0.3u l=0.45u ng=1 m=1 mm_ok=1}
C {devices/lab_pin.sym} 940 -840 0 0 {name=l3 sig_type=std_logic lab=iovdd}
C {sg13_hv_pmos.sym} 1320 -840 0 0 {name=P2 model=sg13_hv_pmos w=0.3u l=0.45u ng=1 m=1 mm_ok=1}
C {sg13_hv_nmos.sym} 1000 -600 0 0 {name=N2 model=sg13_hv_nmos w=1.9u l=0.45u ng=1 m=1 mm_ok=1}
C {devices/lab_pin.sym} 1100 -600 0 1 {name=l4 sig_type=std_logic lab=sub!}
C {sg13_hv_nmos.sym} 1360 -600 0 1 {name=N3 model=sg13_hv_nmos w=1.9u l=0.45u ng=1 m=1 mm_ok=1}
C {devices/lab_pin.sym} 1260 -600 0 0 {name=l5 sig_type=std_logic lab=sub!}
C {devices/lab_pin.sym} 960 -600 0 0 {name=l6 sig_type=std_logic lab=i}
C {devices/lab_pin.sym} 1400 -600 0 1 {name=l7 sig_type=std_logic lab=ib}
C {sg13_hv_pmos.sym} 1650 -840 0 0 {name=P0 model=sg13_hv_pmos w=3.9u l=0.45u ng=1 m=1 mm_ok=1}
C {sg13_hv_nmos.sym} 1650 -600 0 0 {name=N0 model=sg13_hv_nmos w=1.9u l=0.45u ng=1 m=1 mm_ok=1}
C {devices/lab_pin.sym} 1750 -600 0 1 {name=l8 sig_type=std_logic lab=sub!}
C {ptap1.sym} 1890 -310 0 0 {name=R0 model=ptap1 w=1.025e-6 l=1.025e-6}
C {devices/lab_pin.sym} 1890 -260 0 0 {name=l9 sig_type=std_logic lab=sub!}
C {devices/title.sym} 160 0 0 0 {name=l0 author="IHP PDK AUTHORS"}
