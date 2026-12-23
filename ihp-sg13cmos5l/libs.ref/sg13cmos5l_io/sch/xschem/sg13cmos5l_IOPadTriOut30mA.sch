v {xschem version=3.4.7 file_version=1.2}
G {}
K {}
V {}
S {}
E {}
P 4 5 400 -860 740 -860 740 -580 400 -580 400 -860 {dash=8}
P 4 5 780 -1020 1210 -1020 1210 -580 780 -580 780 -1020 {dash=8}
P 4 5 1250 -1020 1660 -1020 1660 -580 1250 -580 1250 -1020 {dash=8}
P 4 5 1510 -500 1880 -500 1880 -330 1510 -330 1510 -500 {dash=8}
T {Gate decode} 400 -884 0 0 0.25 0.25 {}
T {Output driver, 30mA} 780 -1044 0 0 0.25 0.25 {}
T {ESD protection} 1250 -1044 0 0 0.25 0.25 {}
T {Substrate ties} 1510 -524 0 0 0.25 0.25 {}
T {-) sg13cmos5l_IOPadTriOut30mA: tristate output pad with a 30mA driver.
-) c2p_en high: GateDecode drives the P and N clamps from c2p. c2p_en low: both clamps are off.
-) The diodes and the clamps protect pad against iovdd and iovss.} 240 -180 0 0 0.5 0.5 {}
N 280 -720 420 -720 {lab=c2p}
N 280 -920 520 -920 {lab=c2p_en}
N 520 -920 520 -840 {lab=c2p_en}
N 580 -1040 580 -840 {lab=vdd}
N 660 -1080 660 -840 {lab=iovdd}
N 580 -600 580 -280 {lab=vss}
N 720 -680 880 -680 {lab=#net1}
N 720 -760 830 -760 {lab=#net2}
N 830 -920 830 -760 {lab=#net2}
N 830 -920 880 -920 {lab=#net2}
N 980 -1080 980 -1000 {lab=iovdd}
N 920 -840 920 -820 {lab=iovss}
N 980 -600 980 -240 {lab=iovss}
N 980 -840 980 -800 {lab=pad}
N 980 -800 980 -760 {lab=pad}
N 1440 -820 1440 -800 {lab=pad}
N 1440 -800 1440 -780 {lab=pad}
N 1440 -1080 1440 -980 {lab=iovdd}
N 1440 -620 1440 -240 {lab=iovss}
N 1340 -860 1360 -860 {lab=iovss}
N 1340 -740 1360 -740 {lab=iovdd}
N 1580 -470 1580 -450 {lab=vss}
N 1580 -390 1580 -370 {lab=sub!}
N 1780 -470 1780 -450 {lab=iovss}
N 1780 -390 1780 -370 {lab=sub!}
N 980 -800 1440 -800 {lab=pad}
N 1440 -800 1720 -800 {lab=pad}
N 280 -1080 660 -1080 {lab=iovdd}
N 660 -1080 980 -1080 {lab=iovdd}
N 980 -1080 1440 -1080 {lab=iovdd}
N 280 -1040 580 -1040 {lab=vdd}
N 280 -280 580 -280 {lab=vss}
N 280 -240 980 -240 {lab=iovss}
N 980 -240 1440 -240 {lab=iovss}
C {devices/opin.sym} 1720 -800 0 0 {name=p3 lab=pad}
C {devices/ipin.sym} 280 -720 0 0 {name=p1 lab=c2p}
C {devices/ipin.sym} 280 -920 0 0 {name=p2 lab=c2p_en}
C {devices/iopin.sym} 280 -1040 2 0 {name=p5 lab=vdd}
C {devices/iopin.sym} 280 -280 2 0 {name=p6 lab=vss}
C {devices/iopin.sym} 280 -1080 2 0 {name=p4 lab=iovdd}
C {devices/iopin.sym} 280 -240 2 0 {name=p7 lab=iovss}
C {sg13cmos5l_GateDecode.sym} 440 -620 0 0 {name=X2}
C {sg13cmos5l_Clamp_N15N15D.sym} 900 -620 0 0 {name=X3}
C {sg13cmos5l_Clamp_P15N15D.sym} 900 -860 0 0 {name=X0}
C {devices/lab_pin.sym} 920 -820 0 0 {name=l1 sig_type=std_logic lab=iovss}
C {sg13cmos5l_DCPDiode.sym} 1380 -840 0 0 {name=X1}
C {sg13cmos5l_DCNDiode.sym} 1380 -640 0 0 {name=X4}
C {devices/lab_pin.sym} 1340 -860 0 0 {name=l2 sig_type=std_logic lab=iovss}
C {devices/lab_pin.sym} 1340 -740 0 0 {name=l3 sig_type=std_logic lab=iovdd}
C {ptap1.sym} 1580 -420 0 0 {name=R0 model=ptap1 w=4.615e-6 l=4.615e-6}
C {devices/lab_pin.sym} 1580 -470 0 0 {name=l4 sig_type=std_logic lab=vss}
C {devices/lab_pin.sym} 1580 -370 0 0 {name=l5 sig_type=std_logic lab=sub!}
C {ptap1.sym} 1780 -420 0 0 {name=R1 model=ptap1 w=66.56e-6 l=66.56e-6}
C {devices/lab_pin.sym} 1780 -470 0 0 {name=l6 sig_type=std_logic lab=iovss}
C {devices/lab_pin.sym} 1780 -370 0 0 {name=l7 sig_type=std_logic lab=sub!}
C {devices/title.sym} 160 0 0 0 {name=l0 author="IHP PDK AUTHORS"}
