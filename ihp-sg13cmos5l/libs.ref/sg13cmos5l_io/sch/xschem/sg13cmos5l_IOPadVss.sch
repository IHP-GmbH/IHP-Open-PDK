v {xschem version=3.4.7 file_version=1.2}
G {}
K {}
V {}
S {}
E {}
P 4 5 550 -660 960 -660 960 -260 550 -260 550 -660 {dash=8}
P 4 5 1000 -660 1370 -660 1370 -260 1000 -260 1000 -660 {dash=8}
T {ESD protection} 550 -684 0 0 0.25 0.25 {}
T {Substrate ties} 1000 -684 0 0 0.25 0.25 {}
T {-) sg13cmos5l_IOPadVss: vss ground pad.
-) The diodes protect vss against iovdd and iovss.} 240 -140 0 0 0.5 0.5 {}
N 740 -720 740 -640 {lab=iovdd}
N 740 -480 740 -460 {lab=vss}
N 740 -460 740 -440 {lab=vss}
N 740 -280 740 -200 {lab=iovss}
N 640 -520 660 -520 {lab=iovss}
N 640 -400 660 -400 {lab=iovdd}
N 1070 -510 1070 -490 {lab=vss}
N 1070 -430 1070 -410 {lab=sub!}
N 1270 -510 1270 -490 {lab=iovss}
N 1270 -430 1270 -410 {lab=sub!}
N 280 -720 740 -720 {lab=iovdd}
N 280 -680 320 -680 {lab=vdd}
N 280 -460 740 -460 {lab=vss}
N 280 -200 740 -200 {lab=iovss}
C {devices/iopin.sym} 280 -680 2 0 {name=p4 lab=vdd}
C {devices/iopin.sym} 280 -460 2 0 {name=p5 lab=vss}
C {devices/iopin.sym} 280 -720 2 0 {name=p3 lab=iovdd}
C {devices/iopin.sym} 280 -200 2 0 {name=p6 lab=iovss}
C {sg13cmos5l_DCPDiode.sym} 680 -500 0 0 {name=X2}
C {sg13cmos5l_DCNDiode.sym} 680 -300 0 0 {name=X1}
C {devices/lab_pin.sym} 640 -520 0 0 {name=l1 sig_type=std_logic lab=iovss}
C {devices/lab_pin.sym} 640 -400 0 0 {name=l2 sig_type=std_logic lab=iovdd}
C {ptap1.sym} 1070 -460 0 0 {name=R0 model=ptap1 w=4.85e-6 l=4.85e-6}
C {devices/lab_pin.sym} 1070 -510 0 0 {name=l3 sig_type=std_logic lab=vss}
C {devices/lab_pin.sym} 1070 -410 0 0 {name=l4 sig_type=std_logic lab=sub!}
C {ptap1.sym} 1270 -460 0 0 {name=R1 model=ptap1 w=73e-6 l=73e-6}
C {devices/lab_pin.sym} 1270 -510 0 0 {name=l5 sig_type=std_logic lab=iovss}
C {devices/lab_pin.sym} 1270 -410 0 0 {name=l6 sig_type=std_logic lab=sub!}
C {devices/noconn.sym} 320 -680 2 0 {name=p2}
C {devices/title.sym} 160 0 0 0 {name=l0 author="IHP PDK AUTHORS"}
