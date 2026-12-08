v {xschem version=3.4.7 file_version=1.2}
G {}
K {}
V {}
S {}
E {}
P 4 5 700 -860 980 -860 980 -400 700 -400 700 -860 {dash=8}
T {Level shift} 700 -884 0 0 0.25 0.25 {}
T {-) sg13cmos5l_GateLevelUpInv: gate drive of the output-only pad: pgate and ngate both carry not core in the iovdd domain.} 240 -100 0 0 0.5 0.5 {}
N 280 -760 640 -760 {lab=core}
N 640 -760 720 -760 {lab=core}
N 640 -760 640 -500 {lab=core}
N 640 -500 720 -500 {lab=core}
N 960 -760 1100 -760 {lab=pgate}
N 960 -500 1100 -500 {lab=ngate}
N 800 -900 800 -840 {lab=vdd}
N 880 -940 880 -840 {lab=iovdd}
N 880 -680 880 -660 {lab=vss}
N 800 -600 800 -580 {lab=vdd}
N 880 -600 880 -580 {lab=iovdd}
N 880 -420 880 -200 {lab=vss}
N 280 -940 880 -940 {lab=iovdd}
N 280 -900 800 -900 {lab=vdd}
N 280 -200 880 -200 {lab=vss}
C {devices/opin.sym} 1100 -500 0 0 {name=p3 lab=ngate}
C {devices/opin.sym} 1100 -760 0 0 {name=p2 lab=pgate}
C {devices/iopin.sym} 280 -940 2 0 {name=p4 lab=iovdd}
C {devices/ipin.sym} 280 -760 0 0 {name=p1 lab=core}
C {devices/iopin.sym} 280 -900 2 0 {name=p5 lab=vdd}
C {devices/iopin.sym} 280 -200 2 0 {name=p6 lab=vss}
C {sg13cmos5l_LevelUpInv.sym} 740 -700 0 0 {name=X1}
C {sg13cmos5l_LevelUpInv.sym} 740 -440 0 0 {name=X0}
C {devices/lab_pin.sym} 880 -660 0 0 {name=l1 sig_type=std_logic lab=vss}
C {devices/lab_pin.sym} 800 -600 0 0 {name=l2 sig_type=std_logic lab=vdd}
C {devices/lab_pin.sym} 880 -600 0 1 {name=l3 sig_type=std_logic lab=iovdd}
C {devices/title.sym} 160 0 0 0 {name=l0 author="IHP PDK AUTHORS"}
