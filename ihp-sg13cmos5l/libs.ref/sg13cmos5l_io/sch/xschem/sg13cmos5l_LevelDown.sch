v {xschem version=3.4.6 file_version=1.2}
G {}
K {}
V {}
S {}
E {}
P 4 5 500 -960 840 -960 840 -590 500 -590 500 -960 {dash=8}
P 4 5 880 -960 1450 -960 1450 -590 880 -590 880 -960 {dash=8}
P 4 5 1490 -960 1780 -960 1780 -590 1490 -590 1490 -960 {dash=8}
P 4 5 1820 -960 2140 -960 2140 -590 1820 -590 1820 -960 {dash=8}
P 4 5 2180 -960 2410 -960 2410 -590 2180 -590 2180 -960 {dash=8}
P 4 5 1230 -360 1440 -360 1440 -220 1230 -220 1230 -360 {dash=8}
P 4 5 2190 -360 2400 -360 2400 -220 2190 -220 2190 -360 {dash=8}
T {Secondary protection} 500 -984 0 0 0.25 0.25 {}
T {Inverters, iovdd} 880 -984 0 0 0.25 0.25 {}
T {Level down to vdd} 1490 -984 0 0 0.25 0.25 {}
T {Output inverter, vdd} 1820 -984 0 0 0.25 0.25 {}
T {Dummy} 2180 -984 0 0 0.25 0.25 {}
T {Substrate tie} 1230 -384 0 0 0.25 0.25 {}
T {Substrate tie} 2190 -384 0 0 0.25 0.25 {}
T {-) sg13cmos5l_LevelDown: receiver from pad (iovdd domain) to core (vdd domain), core follows pad.
-) The secondary protection limits the current into the first inverter, two inverters buffer in the iovdd domain, N0 and N2 hand the level to the vdd domain, the output inverter drives core.} 240 -140 0 0 0.5 0.5 {}
N 280 -760 520 -760 {lab=pad}
N 740 -1100 740 -840 {lab=iovdd}
N 740 -680 740 -400 {lab=iovss}
N 1020 -880 1100 -880 {lab=iovdd}
N 1100 -1100 1100 -880 {lab=iovdd}
N 1020 -640 1100 -640 {lab=sub!}
N 1020 -850 1020 -760 {lab=padb}
N 1020 -760 1020 -670 {lab=padb}
N 960 -880 980 -880 {lab=#net1}
N 960 -880 960 -760 {lab=#net1}
N 960 -760 960 -640 {lab=#net1}
N 960 -640 980 -640 {lab=#net1}
N 1300 -880 1380 -880 {lab=iovdd}
N 1380 -1100 1380 -880 {lab=iovdd}
N 1300 -640 1380 -640 {lab=sub!}
N 1300 -850 1300 -760 {lab=#net2}
N 1300 -760 1300 -670 {lab=#net2}
N 1240 -880 1260 -880 {lab=padb}
N 1240 -880 1240 -760 {lab=padb}
N 1240 -760 1240 -640 {lab=padb}
N 1240 -640 1260 -640 {lab=padb}
N 1020 -1100 1020 -910 {lab=iovdd}
N 1300 -1100 1300 -910 {lab=iovdd}
N 1020 -610 1020 -400 {lab=iovss}
N 1300 -610 1300 -400 {lab=iovss}
N 820 -760 960 -760 {lab=#net1}
N 1020 -760 1140 -760 {lab=padb}
N 1140 -760 1240 -760 {lab=padb}
N 1140 -800 1140 -760 {lab=padb}
N 1630 -820 1710 -820 {lab=sub!}
N 1630 -640 1710 -640 {lab=sub!}
N 1630 -1060 1630 -850 {lab=vdd}
N 1630 -610 1630 -440 {lab=vss}
N 1630 -790 1630 -730 {lab=#net3}
N 1630 -730 1630 -670 {lab=#net3}
N 1570 -820 1590 -820 {lab=padb}
N 1300 -760 1550 -760 {lab=#net2}
N 1550 -760 1550 -640 {lab=#net2}
N 1550 -640 1590 -640 {lab=#net2}
N 1990 -880 2070 -880 {lab=vdd}
N 2070 -1060 2070 -880 {lab=vdd}
N 1990 -640 2070 -640 {lab=sub!}
N 1990 -850 1990 -760 {lab=core}
N 1990 -760 1990 -670 {lab=core}
N 1930 -880 1950 -880 {lab=#net3}
N 1930 -730 1930 -640 {lab=#net3}
N 1930 -640 1950 -640 {lab=#net3}
N 1990 -1060 1990 -910 {lab=vdd}
N 1990 -610 1990 -440 {lab=vss}
N 1630 -730 1930 -730 {lab=#net3}
N 1990 -760 2190 -760 {lab=core}
N 2240 -880 2260 -880 {lab=vdd}
N 1340 -400 1340 -340 {lab=iovss}
N 1340 -280 1340 -260 {lab=sub!}
N 2300 -440 2300 -340 {lab=vss}
N 2300 -280 2300 -260 {lab=sub!}
N 280 -1100 740 -1100 {lab=iovdd}
N 740 -1100 1020 -1100 {lab=iovdd}
N 1020 -1100 1100 -1100 {lab=iovdd}
N 1100 -1100 1300 -1100 {lab=iovdd}
N 1300 -1100 1380 -1100 {lab=iovdd}
N 1470 -1060 1630 -1060 {lab=vdd}
N 1630 -1060 1990 -1060 {lab=vdd}
N 1990 -1060 2070 -1060 {lab=vdd}
N 1470 -440 1630 -440 {lab=vss}
N 1630 -440 1990 -440 {lab=vss}
N 1990 -440 2300 -440 {lab=vss}
N 280 -400 740 -400 {lab=iovss}
N 740 -400 1020 -400 {lab=iovss}
N 1020 -400 1300 -400 {lab=iovss}
N 1300 -400 1340 -400 {lab=iovss}
N 1930 -880 1930 -730 {lab=#net3}
N 2300 -930 2300 -850 {lab=vdd}
C {devices/opin.sym} 2190 -760 0 0 {name=p2 lab=core}
C {devices/ipin.sym} 280 -760 0 0 {name=p1 lab=pad}
C {devices/iopin.sym} 280 -1100 2 0 {name=p3 lab=iovdd}
C {devices/iopin.sym} 280 -400 2 0 {name=p6 lab=iovss}
C {devices/iopin.sym} 1470 -1060 2 0 {name=p4 lab=vdd}
C {devices/iopin.sym} 1470 -440 2 0 {name=p5 lab=vss}
C {sg13cmos5l_SecondaryProtection.sym} 540 -700 0 0 {name=X0}
C {sg13_hv_pmos.sym} 1000 -880 0 0 {name=P3 model=sg13_hv_pmos w=4.6u l=0.45u ng=2 m=1 mm_ok=1}
C {sg13_hv_nmos.sym} 1000 -640 0 0 {name=N4 model=sg13_hv_nmos w=1.3u l=0.45u ng=1 m=1 mm_ok=1}
C {devices/lab_pin.sym} 1100 -640 0 1 {name=l1 sig_type=std_logic lab=sub!}
C {sg13_hv_pmos.sym} 1280 -880 0 0 {name=P2 model=sg13_hv_pmos w=4.6u l=0.45u ng=2 m=1 mm_ok=1}
C {sg13_hv_nmos.sym} 1280 -640 0 0 {name=N3 model=sg13_hv_nmos w=1.3u l=0.45u ng=1 m=1 mm_ok=1}
C {devices/lab_pin.sym} 1380 -640 0 1 {name=l2 sig_type=std_logic lab=sub!}
C {devices/lab_pin.sym} 1140 -800 0 1 {name=l3 sig_type=std_logic lab=padb}
C {sg13_hv_nmos.sym} 1610 -820 0 0 {name=N0 model=sg13_hv_nmos w=2.65u l=0.45u ng=1 m=1 mm_ok=1}
C {devices/lab_pin.sym} 1710 -820 0 1 {name=l4 sig_type=std_logic lab=sub!}
C {sg13_hv_nmos.sym} 1610 -640 0 0 {name=N2 model=sg13_hv_nmos w=2.65u l=0.45u ng=1 m=1 mm_ok=1}
C {devices/lab_pin.sym} 1710 -640 0 1 {name=l5 sig_type=std_logic lab=sub!}
C {devices/lab_pin.sym} 1570 -820 0 0 {name=l6 sig_type=std_logic lab=padb}
C {sg13_lv_pmos.sym} 1970 -880 0 0 {name=P1 model=sg13_lv_pmos w=4.75u l=0.13u ng=1 m=1 mm_ok=1}
C {sg13_lv_nmos.sym} 1970 -640 0 0 {name=N1 model=sg13_lv_nmos w=2.75u l=0.13u ng=1 m=1 mm_ok=1}
C {devices/lab_pin.sym} 2070 -640 0 1 {name=l7 sig_type=std_logic lab=sub!}
C {sg13_hv_pmos.sym} 2280 -880 0 0 {name=P0 model=sg13_hv_pmos w=4.65u l=0.45u ng=1 m=1 mm_ok=1}
C {devices/lab_pin.sym} 2300 -930 0 1 {name=l8 sig_type=std_logic lab=vdd}
C {devices/lab_pin.sym} 2240 -880 0 0 {name=l9 sig_type=std_logic lab=vdd}
C {ptap1.sym} 1340 -310 0 0 {name=R1 model=ptap1 w=0.985e-6 l=0.985e-6}
C {devices/lab_pin.sym} 1340 -260 0 0 {name=l10 sig_type=std_logic lab=sub!}
C {ptap1.sym} 2300 -310 0 0 {name=R0 model=ptap1 w=1.42e-6 l=1.42e-6}
C {devices/lab_pin.sym} 2300 -260 0 0 {name=l11 sig_type=std_logic lab=sub!}
C {devices/title.sym} 160 0 0 0 {name=l0 author="IHP PDK AUTHORS"}
