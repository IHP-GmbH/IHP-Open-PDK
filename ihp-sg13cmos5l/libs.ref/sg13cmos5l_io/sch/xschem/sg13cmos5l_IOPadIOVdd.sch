v {xschem version=3.4.7 file_version=1.2}
G {}
K {}
V {}
S {}
E {}
P 4 5 390 -740 1080 -740 1080 -440 390 -440 390 -740 {dash=8}
P 4 5 1120 -740 1480 -740 1480 -440 1120 -440 1120 -740 {dash=8}
P 4 5 1520 -740 1900 -740 1900 -440 1520 -440 1520 -740 {dash=8}
T {RC trigger} 390 -764 0 0 0.25 0.25 {}
T {Supply clamp} 1120 -764 0 0 0.25 0.25 {}
T {Substrate ties} 1520 -764 0 0 0.25 0.25 {}
T {-) sg13cmos5l_IOPadIOVdd: iovdd supply pad with an RC-triggered clamp.
-) A fast rise of iovdd holds the inverter input low through R and C: the inverter turns the clamp on and the ESD current flows to iovss.
-) In operation the inverter input sits at iovdd and the clamp is off.} 240 -180 0 0 0.5 0.5 {}
N 480 -880 480 -720 {lab=iovdd}
N 480 -560 720 -560 {lab=#net1}
N 960 -880 960 -640 {lab=iovdd}
N 920 -460 920 -240 {lab=iovss}
N 1060 -560 1140 -560 {lab=#net2}
N 1240 -880 1240 -640 {lab=iovdd}
N 1240 -480 1240 -240 {lab=iovss}
N 1590 -610 1590 -590 {lab=vss}
N 1590 -530 1590 -510 {lab=sub!}
N 1790 -610 1790 -590 {lab=iovss}
N 1790 -530 1790 -510 {lab=sub!}
N 280 -880 480 -880 {lab=iovdd}
N 480 -880 960 -880 {lab=iovdd}
N 960 -880 1240 -880 {lab=iovdd}
N 280 -840 320 -840 {lab=vdd}
N 280 -240 920 -240 {lab=iovss}
N 920 -240 1240 -240 {lab=iovss}
C {devices/iopin.sym} 280 -840 2 0 {name=p3 lab=vdd}
C {devices/iopin.sym} 280 -280 2 0 {name=p4 lab=vss}
C {devices/iopin.sym} 280 -880 2 0 {name=p2 lab=iovdd}
C {devices/iopin.sym} 280 -240 2 0 {name=p5 lab=iovss}
C {sg13cmos5l_RCClampResistor.sym} 440 -580 0 0 {name=X3}
C {sg13cmos5l_RCClampInverter.sym} 740 -480 0 0 {name=X2}
C {sg13cmos5l_Clamp_N43N43D4R.sym} 1160 -500 0 0 {name=X1}
C {ptap1.sym} 1590 -560 0 0 {name=R0 model=ptap1 w=4.9e-6 l=4.9e-6}
C {devices/lab_pin.sym} 1590 -610 0 0 {name=l1 sig_type=std_logic lab=vss}
C {devices/lab_pin.sym} 1590 -510 0 0 {name=l2 sig_type=std_logic lab=sub!}
C {ptap1.sym} 1790 -560 0 0 {name=R1 model=ptap1 w=44.535e-6 l=44.535e-6}
C {devices/lab_pin.sym} 1790 -610 0 0 {name=l3 sig_type=std_logic lab=iovss}
C {devices/lab_pin.sym} 1790 -510 0 0 {name=l4 sig_type=std_logic lab=sub!}
C {devices/noconn.sym} 320 -840 2 0 {name=p1}
C {devices/title.sym} 160 0 0 0 {name=l0 author="IHP PDK AUTHORS"}
