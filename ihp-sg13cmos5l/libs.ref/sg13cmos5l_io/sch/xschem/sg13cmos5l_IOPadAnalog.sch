v {xschem version=3.4.7 file_version=1.2}
G {}
K {}
V {}
S {}
E {}
P 4 5 420 -1080 910 -1080 910 -600 420 -600 420 -1080 {dash=8}
P 4 5 950 -1080 1350 -1080 1350 -600 950 -600 950 -1080 {dash=8}
P 4 5 1390 -1080 1800 -1080 1800 -600 1390 -600 1390 -1080 {dash=8}
P 4 5 1650 -540 2030 -540 2030 -370 1650 -370 1650 -540 {dash=8}
T {Core side} 420 -1104 0 0 0.25 0.25 {}
T {Clamp transistors, off} 950 -1104 0 0 0.25 0.25 {}
T {ESD protection} 1390 -1104 0 0 0.25 0.25 {}
T {Substrate ties} 1650 -564 0 0 0.25 0.25 {}
T {-) sg13cmos5l_IOPadAnalog: analog pad.
-) padres reaches pad through the secondary protection (a series resistor and two diodes).
-) padbare is the pad metal itself, a 1 mOhm resistor in the SPICE model.
-) The clamp transistors are off, their gates tied to their sources. With the diodes they protect pad.} 260 -200 0 0 0.5 0.5 {}
N 300 -940 440 -940 {lab=padres}
N 520 -1220 520 -1020 {lab=iovdd}
N 520 -860 520 -840 {lab=iovss}
N 740 -940 820 -940 {lab=pad}
N 820 -940 820 -840 {lab=pad}
N 820 -840 820 -820 {lab=pad}
N 820 -760 820 -720 {lab=padbare}
N 300 -720 820 -720 {lab=padbare}
N 1130 -1220 1130 -1060 {lab=iovdd}
N 1070 -900 1070 -880 {lab=iovss}
N 1130 -620 1130 -260 {lab=iovss}
N 1130 -900 1130 -840 {lab=pad}
N 1130 -840 1130 -780 {lab=pad}
N 1580 -860 1580 -840 {lab=pad}
N 1580 -840 1580 -820 {lab=pad}
N 1580 -1220 1580 -1020 {lab=iovdd}
N 1580 -660 1580 -260 {lab=iovss}
N 1480 -900 1500 -900 {lab=iovss}
N 1480 -780 1500 -780 {lab=iovdd}
N 820 -840 1130 -840 {lab=pad}
N 1130 -840 1580 -840 {lab=pad}
N 1580 -840 1860 -840 {lab=pad}
N 1720 -510 1720 -490 {lab=vss}
N 1720 -430 1720 -410 {lab=sub!}
N 1920 -510 1920 -490 {lab=iovss}
N 1920 -430 1920 -410 {lab=sub!}
N 300 -1220 520 -1220 {lab=iovdd}
N 520 -1220 1130 -1220 {lab=iovdd}
N 1130 -1220 1580 -1220 {lab=iovdd}
N 300 -1180 340 -1180 {lab=vdd}
N 300 -260 1130 -260 {lab=iovss}
N 1130 -260 1580 -260 {lab=iovss}
C {devices/iopin.sym} 1860 -840 0 0 {name=p4 lab=pad}
C {devices/iopin.sym} 300 -940 2 0 {name=p2 lab=padres}
C {devices/iopin.sym} 300 -1180 2 0 {name=p6 lab=vdd}
C {devices/iopin.sym} 300 -300 2 0 {name=p7 lab=vss}
C {devices/iopin.sym} 300 -1220 2 0 {name=p5 lab=iovdd}
C {devices/iopin.sym} 300 -260 2 0 {name=p8 lab=iovss}
C {devices/iopin.sym} 300 -720 2 0 {name=p3 lab=padbare}
C {sg13cmos5l_SecondaryProtection.sym} 720 -880 0 1 {name=X3}
C {devices/lab_pin.sym} 520 -840 0 0 {name=l1 sig_type=std_logic lab=iovss}
C {devices/res.sym} 820 -790 0 0 {name=Rpadbare
value=1m
footprint=1206
device=resistor
m=1}
C {sg13cmos5l_Clamp_N20N0D.sym} 1050 -640 0 0 {name=X4}
C {sg13cmos5l_Clamp_P20N0D.sym} 1050 -920 0 0 {name=X0}
C {devices/lab_pin.sym} 1070 -880 0 0 {name=l2 sig_type=std_logic lab=iovss}
C {sg13cmos5l_DCPDiode.sym} 1520 -880 0 0 {name=X2}
C {sg13cmos5l_DCNDiode.sym} 1520 -680 0 0 {name=X5}
C {devices/lab_pin.sym} 1480 -900 0 0 {name=l3 sig_type=std_logic lab=iovss}
C {devices/lab_pin.sym} 1480 -780 0 0 {name=l4 sig_type=std_logic lab=iovdd}
C {ptap1.sym} 1720 -460 0 0 {name=R0 model=ptap1 w=4.885e-6 l=4.885e-6}
C {devices/lab_pin.sym} 1720 -510 0 0 {name=l5 sig_type=std_logic lab=vss}
C {devices/lab_pin.sym} 1720 -410 0 0 {name=l6 sig_type=std_logic lab=sub!}
C {ptap1.sym} 1920 -460 0 0 {name=R1 model=ptap1 w=65.575e-6 l=65.575e-6}
C {devices/lab_pin.sym} 1920 -510 0 0 {name=l7 sig_type=std_logic lab=iovss}
C {devices/lab_pin.sym} 1920 -410 0 0 {name=l8 sig_type=std_logic lab=sub!}
C {devices/noconn.sym} 340 -1180 2 0 {name=p1}
C {devices/title.sym} 160 0 0 0 {name=l0 author="IHP PDK AUTHORS"}
