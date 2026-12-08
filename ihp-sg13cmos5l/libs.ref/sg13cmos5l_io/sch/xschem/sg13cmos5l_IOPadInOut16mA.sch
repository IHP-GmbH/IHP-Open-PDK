v {xschem version=3.4.7 file_version=1.2}
G {}
K {}
V {}
S {}
E {}
P 4 5 400 -920 740 -920 740 -600 400 -600 400 -920 {dash=8}
P 4 5 780 -1080 1200 -1080 1200 -600 780 -600 780 -1080 {dash=8}
P 4 5 1280 -1080 1690 -1080 1690 -600 1280 -600 1280 -1080 {dash=8}
P 4 5 400 -550 740 -550 740 -320 400 -320 400 -550 {dash=8}
P 4 5 1540 -550 1910 -550 1910 -320 1540 -320 1540 -550 {dash=8}
T {Gate decode} 400 -944 0 0 0.25 0.25 {}
T {Output driver, 16mA} 780 -1104 0 0 0.25 0.25 {}
T {ESD protection} 1280 -1104 0 0 0.25 0.25 {}
T {Receiver, iovdd to vdd} 400 -574 0 0 0.25 0.25 {}
T {Substrate ties} 1540 -574 0 0 0.25 0.25 {}
T {-) sg13cmos5l_IOPadInOut16mA: bidirectional pad with a 16mA driver.
-) c2p_en high: GateDecode drives the P and N clamps from c2p. c2p_en low: both clamps are off.
-) LevelDown returns the pad level as p2c in the vdd domain.
-) The diodes and the clamps protect pad against iovdd and iovss.} 240 -200 0 0 0.5 0.5 {}
N 280 -780 420 -780 {lab=c2p}
N 280 -980 520 -980 {lab=c2p_en}
N 520 -980 520 -900 {lab=c2p_en}
N 580 -1100 580 -900 {lab=vdd}
N 660 -1140 660 -900 {lab=iovdd}
N 580 -660 580 -640 {lab=vss}
N 720 -740 880 -740 {lab=#net1}
N 720 -820 830 -820 {lab=#net2}
N 830 -980 830 -820 {lab=#net2}
N 830 -980 880 -980 {lab=#net2}
N 980 -1140 980 -1060 {lab=iovdd}
N 920 -900 920 -880 {lab=iovss}
N 980 -660 980 -260 {lab=iovss}
N 980 -900 980 -860 {lab=pad}
N 980 -860 980 -820 {lab=pad}
N 1470 -880 1470 -860 {lab=pad}
N 1470 -860 1470 -840 {lab=pad}
N 1470 -1140 1470 -1040 {lab=iovdd}
N 1470 -680 1470 -260 {lab=iovss}
N 1370 -920 1390 -920 {lab=iovss}
N 1370 -800 1390 -800 {lab=iovdd}
N 280 -420 420 -420 {lab=p2c}
N 480 -520 480 -500 {lab=vdd}
N 560 -520 560 -500 {lab=iovdd}
N 480 -340 480 -300 {lab=vss}
N 560 -340 560 -260 {lab=iovss}
N 720 -420 1240 -420 {lab=pad}
N 1240 -860 1240 -420 {lab=pad}
N 1610 -490 1610 -470 {lab=vss}
N 1610 -410 1610 -390 {lab=sub!}
N 1810 -490 1810 -470 {lab=iovss}
N 1810 -410 1810 -390 {lab=sub!}
N 980 -860 1240 -860 {lab=pad}
N 1240 -860 1470 -860 {lab=pad}
N 1470 -860 1750 -860 {lab=pad}
N 280 -1140 660 -1140 {lab=iovdd}
N 660 -1140 980 -1140 {lab=iovdd}
N 980 -1140 1470 -1140 {lab=iovdd}
N 280 -1100 580 -1100 {lab=vdd}
N 280 -300 480 -300 {lab=vss}
N 280 -260 560 -260 {lab=iovss}
N 560 -260 980 -260 {lab=iovss}
N 980 -260 1470 -260 {lab=iovss}
C {devices/iopin.sym} 1750 -860 0 0 {name=p4 lab=pad}
C {devices/ipin.sym} 280 -780 0 0 {name=p1 lab=c2p}
C {devices/opin.sym} 280 -420 2 0 {name=p3 lab=p2c}
C {devices/ipin.sym} 280 -980 0 0 {name=p2 lab=c2p_en}
C {devices/iopin.sym} 280 -1100 2 0 {name=p6 lab=vdd}
C {devices/iopin.sym} 280 -300 2 0 {name=p7 lab=vss}
C {devices/iopin.sym} 280 -1140 2 0 {name=p5 lab=iovdd}
C {devices/iopin.sym} 280 -260 2 0 {name=p8 lab=iovss}
C {sg13cmos5l_GateDecode.sym} 440 -680 0 0 {name=X2}
C {devices/lab_pin.sym} 580 -640 0 0 {name=l1 sig_type=std_logic lab=vss}
C {sg13cmos5l_Clamp_N8N8D.sym} 900 -680 0 0 {name=X3}
C {sg13cmos5l_Clamp_P8N8D.sym} 900 -920 0 0 {name=X0}
C {devices/lab_pin.sym} 920 -880 0 0 {name=l2 sig_type=std_logic lab=iovss}
C {sg13cmos5l_DCPDiode.sym} 1410 -900 0 0 {name=X1}
C {sg13cmos5l_DCNDiode.sym} 1410 -700 0 0 {name=X5}
C {devices/lab_pin.sym} 1370 -920 0 0 {name=l3 sig_type=std_logic lab=iovss}
C {devices/lab_pin.sym} 1370 -800 0 0 {name=l4 sig_type=std_logic lab=iovdd}
C {sg13cmos5l_LevelDown.sym} 700 -360 0 1 {name=X4}
C {devices/lab_pin.sym} 480 -520 0 0 {name=l5 sig_type=std_logic lab=vdd}
C {devices/lab_pin.sym} 560 -520 0 0 {name=l6 sig_type=std_logic lab=iovdd}
C {ptap1.sym} 1610 -440 0 0 {name=R0 model=ptap1 w=4.355e-6 l=4.355e-6}
C {devices/lab_pin.sym} 1610 -490 0 0 {name=l7 sig_type=std_logic lab=vss}
C {devices/lab_pin.sym} 1610 -390 0 0 {name=l8 sig_type=std_logic lab=sub!}
C {ptap1.sym} 1810 -440 0 0 {name=R1 model=ptap1 w=66.71e-6 l=66.71e-6}
C {devices/lab_pin.sym} 1810 -490 0 0 {name=l9 sig_type=std_logic lab=iovss}
C {devices/lab_pin.sym} 1810 -390 0 0 {name=l10 sig_type=std_logic lab=sub!}
C {devices/title.sym} 160 0 0 0 {name=l0 author="IHP PDK AUTHORS"}
