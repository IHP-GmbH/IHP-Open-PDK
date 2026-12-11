v {xschem version=3.4.7 file_version=1.2}
G {}
K {}
V {}
S {}
E {}
P 4 5 500 -1060 1060 -1060 1060 -600 500 -600 500 -1060 {dash=8}
P 4 5 1100 -1060 1400 -1060 1400 -600 1100 -600 1100 -1060 {dash=8}
P 4 5 860 -530 1100 -530 1100 -340 860 -340 860 -530 {dash=8}
T {Gate logic, vdd} 500 -1084 0 0 0.25 0.25 {}
T {Level shifters} 1100 -1084 0 0 0.25 0.25 {}
T {Tie} 860 -554 0 0 0.25 0.25 {}
T {-) sg13cmos5l_GateDecode: gate decode of the tristate driver.
-) pgate = level-shifted NAND(core, en), ngate = level-shifted NOR(core, not en).
-) en high: pgate and ngate both follow not core, so pad follows core. en low: pgate high and ngate low, both clamps off.} 240 -180 0 0 0.5 0.5 {}
N 920 -960 1140 -960 {lab=#net1}
N 920 -700 1140 -700 {lab=#net2}
N 640 -680 780 -680 {lab=#net3}
N 280 -980 740 -980 {lab=core}
N 740 -980 780 -980 {lab=core}
N 740 -980 740 -720 {lab=core}
N 740 -720 780 -720 {lab=core}
N 280 -860 480 -860 {lab=en}
N 480 -940 780 -940 {lab=en}
N 480 -940 480 -860 {lab=en}
N 480 -860 480 -680 {lab=en}
N 480 -680 520 -680 {lab=en}
N 1380 -960 1520 -960 {lab=pgate}
N 1380 -700 1520 -700 {lab=ngate}
N 840 -1100 840 -1020 {lab=vdd}
N 1220 -1100 1220 -1040 {lab=vdd}
N 1300 -1140 1300 -1040 {lab=iovdd}
N 840 -900 840 -880 {lab=vss}
N 1300 -880 1300 -860 {lab=vss}
N 840 -780 840 -760 {lab=vdd}
N 840 -640 840 -280 {lab=vss}
N 560 -760 560 -740 {lab=vdd}
N 560 -620 560 -280 {lab=vss}
N 1220 -800 1220 -780 {lab=vdd}
N 1300 -620 1300 -280 {lab=vss}
N 1300 -800 1300 -780 {lab=iovdd}
N 940 -500 940 -480 {lab=vdd}
N 900 -360 900 -280 {lab=vss}
N 280 -1140 1300 -1140 {lab=iovdd}
N 280 -1100 840 -1100 {lab=vdd}
N 840 -1100 1220 -1100 {lab=vdd}
N 280 -280 560 -280 {lab=vss}
N 560 -280 840 -280 {lab=vss}
N 840 -280 900 -280 {lab=vss}
N 900 -280 1300 -280 {lab=vss}
C {devices/opin.sym} 1520 -700 0 0 {name=p4 lab=ngate}
C {devices/opin.sym} 1520 -960 0 0 {name=p3 lab=pgate}
C {devices/ipin.sym} 280 -980 0 0 {name=p1 lab=core}
C {devices/ipin.sym} 280 -860 0 0 {name=p2 lab=en}
C {devices/iopin.sym} 280 -1140 2 0 {name=p5 lab=iovdd}
C {devices/iopin.sym} 280 -1100 2 0 {name=p6 lab=vdd}
C {devices/iopin.sym} 280 -280 2 0 {name=p7 lab=vss}
C {sg13cmos5l_io_nand2_x1.sym} 800 -920 0 0 {name=X5}
C {sg13cmos5l_io_nor2_x1.sym} 800 -660 0 0 {name=X3}
C {sg13cmos5l_io_inv_x1.sym} 540 -640 0 0 {name=X1}
C {sg13cmos5l_LevelUp.sym} 1160 -900 0 0 {name=X2}
C {sg13cmos5l_LevelUp.sym} 1160 -640 0 0 {name=X4}
C {sg13cmos5l_io_tie.sym} 880 -380 0 0 {name=X0}
C {devices/lab_pin.sym} 840 -880 0 0 {name=l1 sig_type=std_logic lab=vss}
C {devices/lab_pin.sym} 1300 -860 0 0 {name=l2 sig_type=std_logic lab=vss}
C {devices/lab_pin.sym} 840 -780 0 0 {name=l3 sig_type=std_logic lab=vdd}
C {devices/lab_pin.sym} 560 -760 0 0 {name=l4 sig_type=std_logic lab=vdd}
C {devices/lab_pin.sym} 1220 -800 0 0 {name=l5 sig_type=std_logic lab=vdd}
C {devices/lab_pin.sym} 1300 -800 0 1 {name=l6 sig_type=std_logic lab=iovdd}
C {devices/lab_pin.sym} 940 -500 0 0 {name=l7 sig_type=std_logic lab=vdd}
C {devices/title.sym} 160 0 0 0 {name=l0 author="IHP PDK AUTHORS"}
