v {xschem version=3.4.7 file_version=1.2}
G {}
K {}
V {}
S {}
E {}
P 4 5 300 -1000 740 -1000 740 -600 300 -600 300 -1000 {dash=8}
P 4 5 780 -1000 1190 -1000 1190 -600 780 -600 780 -1000 {dash=8}
P 4 5 1040 -540 1420 -540 1420 -370 1040 -370 1040 -540 {dash=8}
T {Receiver, iovdd to vdd} 300 -1024 0 0 0.25 0.25 {}
T {ESD protection} 780 -1024 0 0 0.25 0.25 {}
T {Substrate ties} 1040 -564 0 0 0.25 0.25 {}
T {-) sg13cmos5l_IOPadIn: input pad.
-) LevelDown returns the pad level as p2c in the vdd domain, behind its secondary protection resistor.
-) The diodes protect pad against iovdd and iovss.} 240 -180 0 0 0.5 0.5 {}
N 280 -800 420 -800 {lab=p2c}
N 480 -1060 480 -880 {lab=vdd}
N 560 -1100 560 -880 {lab=iovdd}
N 480 -720 480 -280 {lab=vss}
N 560 -720 560 -240 {lab=iovss}
N 970 -820 970 -800 {lab=pad}
N 970 -800 970 -780 {lab=pad}
N 970 -1100 970 -980 {lab=iovdd}
N 970 -620 970 -240 {lab=iovss}
N 870 -860 890 -860 {lab=iovss}
N 870 -740 890 -740 {lab=iovdd}
N 720 -800 970 -800 {lab=pad}
N 970 -800 1250 -800 {lab=pad}
N 1110 -510 1110 -490 {lab=vss}
N 1110 -430 1110 -410 {lab=sub!}
N 1310 -510 1310 -490 {lab=iovss}
N 1310 -430 1310 -410 {lab=sub!}
N 280 -1100 560 -1100 {lab=iovdd}
N 560 -1100 970 -1100 {lab=iovdd}
N 280 -1060 480 -1060 {lab=vdd}
N 280 -280 480 -280 {lab=vss}
N 280 -240 560 -240 {lab=iovss}
N 560 -240 970 -240 {lab=iovss}
C {devices/ipin.sym} 1250 -800 2 0 {name=p2 lab=pad}
C {devices/opin.sym} 280 -800 2 0 {name=p1 lab=p2c}
C {devices/iopin.sym} 280 -1060 2 0 {name=p4 lab=vdd}
C {devices/iopin.sym} 280 -280 2 0 {name=p5 lab=vss}
C {devices/iopin.sym} 280 -1100 2 0 {name=p3 lab=iovdd}
C {devices/iopin.sym} 280 -240 2 0 {name=p6 lab=iovss}
C {sg13cmos5l_LevelDown.sym} 700 -740 0 1 {name=X0}
C {sg13cmos5l_DCPDiode.sym} 910 -840 0 0 {name=X1}
C {sg13cmos5l_DCNDiode.sym} 910 -640 0 0 {name=X2}
C {devices/lab_pin.sym} 870 -860 0 0 {name=l1 sig_type=std_logic lab=iovss}
C {devices/lab_pin.sym} 870 -740 0 0 {name=l2 sig_type=std_logic lab=iovdd}
C {ptap1.sym} 1110 -460 0 0 {name=R0 model=ptap1 w=4.61e-6 l=4.61e-6}
C {devices/lab_pin.sym} 1110 -510 0 0 {name=l3 sig_type=std_logic lab=vss}
C {devices/lab_pin.sym} 1110 -410 0 0 {name=l4 sig_type=std_logic lab=sub!}
C {ptap1.sym} 1310 -460 0 0 {name=R1 model=ptap1 w=73.145e-6 l=73.145e-6}
C {devices/lab_pin.sym} 1310 -510 0 0 {name=l5 sig_type=std_logic lab=iovss}
C {devices/lab_pin.sym} 1310 -410 0 0 {name=l6 sig_type=std_logic lab=sub!}
C {devices/title.sym} 160 0 0 0 {name=l0 author="IHP PDK AUTHORS"}
