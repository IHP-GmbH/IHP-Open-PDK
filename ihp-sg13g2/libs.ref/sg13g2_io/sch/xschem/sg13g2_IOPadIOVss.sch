v {xschem version=3.4.7 file_version=1.2}
G {}
K {}
V {}
S {}
E {}
P 4 5 550 -490 1230 -490 1230 -260 550 -260 550 -490 {dash=8}
P 4 5 1270 -490 1650 -490 1650 -260 1270 -260 1270 -490 {dash=8}
T {ESD protection} 550 -514 0 0 0.25 0.25 {}
T {Substrate ties} 1270 -514 0 0 0.25 0.25 {}
T {-) sg13g2_IOPadIOVss: iovss ground pad.
-) DCPDiode protects iovss against iovdd.
-) DCNDiode has both terminals on iovss in this cell, only its guard ring sits on iovdd.} 240 -180 0 0 0.5 0.5 {}
N 740 -600 740 -440 {lab=iovdd}
N 740 -280 740 -240 {lab=iovss}
N 1040 -280 1040 -240 {lab=iovss}
N 1040 -460 1040 -440 {lab=iovss}
N 640 -320 660 -320 {lab=iovss}
N 940 -400 960 -400 {lab=iovdd}
N 1340 -430 1340 -410 {lab=vss}
N 1340 -350 1340 -330 {lab=sub!}
N 1540 -430 1540 -410 {lab=iovss}
N 1540 -350 1540 -330 {lab=sub!}
N 280 -600 740 -600 {lab=iovdd}
N 280 -560 320 -560 {lab=vdd}
N 280 -240 740 -240 {lab=iovss}
N 740 -240 1040 -240 {lab=iovss}
C {devices/iopin.sym} 280 -560 2 0 {name=p4 lab=vdd}
C {devices/iopin.sym} 280 -280 2 0 {name=p5 lab=vss}
C {devices/iopin.sym} 280 -600 2 0 {name=p3 lab=iovdd}
C {devices/iopin.sym} 280 -240 2 0 {name=p6 lab=iovss}
C {sg13g2_DCPDiode.sym} 680 -300 0 0 {name=X2}
C {sg13g2_DCNDiode.sym} 980 -300 0 0 {name=X3}
C {devices/lab_pin.sym} 1040 -460 0 0 {name=l1 sig_type=std_logic lab=iovss}
C {devices/lab_pin.sym} 640 -320 0 0 {name=l2 sig_type=std_logic lab=iovss}
C {devices/lab_pin.sym} 940 -400 0 0 {name=l3 sig_type=std_logic lab=iovdd}
C {ptap1.sym} 1340 -380 0 0 {name=R1 model=ptap1 w=4.9e-6 l=4.9e-6}
C {devices/lab_pin.sym} 1340 -430 0 0 {name=l4 sig_type=std_logic lab=vss}
C {devices/lab_pin.sym} 1340 -330 0 0 {name=l5 sig_type=std_logic lab=sub!}
C {ptap1.sym} 1540 -380 0 0 {name=R0 model=ptap1 w=74.075e-6 l=74.075e-6}
C {devices/lab_pin.sym} 1540 -430 0 0 {name=l6 sig_type=std_logic lab=iovss}
C {devices/lab_pin.sym} 1540 -330 0 0 {name=l7 sig_type=std_logic lab=sub!}
C {devices/noconn.sym} 320 -560 2 0 {name=p2}
C {devices/title.sym} 160 0 0 0 {name=l0 author="IHP PDK AUTHORS"}
