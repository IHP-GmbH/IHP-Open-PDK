v {xschem version=3.4.7 file_version=1.2}
G {}
K {}
V {}
S {}
E {}
P 4 5 400 -860 740 -860 740 -580 400 -580 400 -860 {dash=8}
P 4 5 780 -1020 1180 -1020 1180 -580 780 -580 780 -1020 {dash=8}
P 4 5 1220 -1020 1600 -1020 1600 -580 1220 -580 1220 -1020 {dash=8}
P 4 5 1480 -500 1850 -500 1850 -330 1480 -330 1480 -500 {dash=8}
T {Gate decode} 400 -884 0 0 0.25 0.25 {}
T {Output driver, 30mA} 780 -1044 0 0 0.25 0.25 {}
T {ESD protection} 1220 -1044 0 0 0.25 0.25 {}
T {Substrate ties} 1480 -524 0 0 0.25 0.25 {}
T {-) sg13g2_IOPadTriOut30mA: tristate output pad with a 30mA driver.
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
N 1410 -820 1410 -800 {lab=pad}
N 1410 -800 1410 -780 {lab=pad}
N 1410 -1080 1410 -980 {lab=iovdd}
N 1410 -620 1410 -240 {lab=iovss}
N 1310 -860 1330 -860 {lab=iovss}
N 1310 -740 1330 -740 {lab=iovdd}
N 1550 -470 1550 -450 {lab=vss}
N 1550 -390 1550 -370 {lab=sub!}
N 1750 -470 1750 -450 {lab=iovss}
N 1750 -390 1750 -370 {lab=sub!}
N 980 -800 1410 -800 {lab=pad}
N 1410 -800 1690 -800 {lab=pad}
N 280 -1080 660 -1080 {lab=iovdd}
N 660 -1080 980 -1080 {lab=iovdd}
N 980 -1080 1410 -1080 {lab=iovdd}
N 280 -1040 580 -1040 {lab=vdd}
N 280 -280 580 -280 {lab=vss}
N 280 -240 980 -240 {lab=iovss}
N 980 -240 1410 -240 {lab=iovss}
C {devices/opin.sym} 1690 -800 0 0 {name=p3 lab=pad}
C {devices/ipin.sym} 280 -720 0 0 {name=p1 lab=c2p}
C {devices/ipin.sym} 280 -920 0 0 {name=p2 lab=c2p_en}
C {devices/iopin.sym} 280 -1040 2 0 {name=p5 lab=vdd}
C {devices/iopin.sym} 280 -280 2 0 {name=p6 lab=vss}
C {devices/iopin.sym} 280 -1080 2 0 {name=p4 lab=iovdd}
C {devices/iopin.sym} 280 -240 2 0 {name=p7 lab=iovss}
C {sg13g2_GateDecode.sym} 440 -620 0 0 {name=X2}
C {sg13g2_Clamp_N15N15D.sym} 900 -620 0 0 {name=X3}
C {sg13g2_Clamp_P15N15D.sym} 900 -860 0 0 {name=X0}
C {devices/lab_pin.sym} 920 -820 0 0 {name=l1 sig_type=std_logic lab=iovss}
C {sg13g2_DCPDiode.sym} 1350 -840 0 0 {name=X1}
C {sg13g2_DCNDiode.sym} 1350 -640 0 0 {name=X4}
C {devices/lab_pin.sym} 1310 -860 0 0 {name=l2 sig_type=std_logic lab=iovss}
C {devices/lab_pin.sym} 1310 -740 0 0 {name=l3 sig_type=std_logic lab=iovdd}
C {ptap1.sym} 1550 -420 0 0 {name=R0 model=ptap1 w=4.615e-6 l=4.615e-6}
C {devices/lab_pin.sym} 1550 -470 0 0 {name=l4 sig_type=std_logic lab=vss}
C {devices/lab_pin.sym} 1550 -370 0 0 {name=l5 sig_type=std_logic lab=sub!}
C {ptap1.sym} 1750 -420 0 0 {name=R1 model=ptap1 w=66.56e-6 l=66.56e-6}
C {devices/lab_pin.sym} 1750 -470 0 0 {name=l6 sig_type=std_logic lab=iovss}
C {devices/lab_pin.sym} 1750 -370 0 0 {name=l7 sig_type=std_logic lab=sub!}
C {devices/title.sym} 160 0 0 0 {name=l0 author="IHP PDK AUTHORS"}
