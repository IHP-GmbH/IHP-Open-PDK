v {xschem version=3.4.7 file_version=1.2}
G {}
K {}
V {}
S {}
E {}
P 4 5 400 -920 740 -920 740 -600 400 -600 400 -920 {dash=8}
P 4 5 780 -1080 1180 -1080 1180 -600 780 -600 780 -1080 {dash=8}
P 4 5 1260 -1080 1640 -1080 1640 -600 1260 -600 1260 -1080 {dash=8}
P 4 5 400 -550 740 -550 740 -320 400 -320 400 -550 {dash=8}
P 4 5 1520 -550 1900 -550 1900 -320 1520 -320 1520 -550 {dash=8}
T {Gate decode} 400 -944 0 0 0.25 0.25 {}
T {Output driver, 30mA} 780 -1104 0 0 0.25 0.25 {}
T {ESD protection} 1260 -1104 0 0 0.25 0.25 {}
T {Receiver, iovdd to vdd} 400 -574 0 0 0.25 0.25 {}
T {Substrate ties} 1520 -574 0 0 0.25 0.25 {}
T {-) sg13g2_IOPadInOut30mA: bidirectional pad with a 30mA driver.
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
N 1450 -880 1450 -860 {lab=pad}
N 1450 -860 1450 -840 {lab=pad}
N 1450 -1140 1450 -1040 {lab=iovdd}
N 1450 -680 1450 -260 {lab=iovss}
N 1350 -920 1370 -920 {lab=iovss}
N 1350 -800 1370 -800 {lab=iovdd}
N 280 -420 420 -420 {lab=p2c}
N 480 -520 480 -500 {lab=vdd}
N 560 -520 560 -500 {lab=iovdd}
N 480 -340 480 -300 {lab=vss}
N 560 -340 560 -260 {lab=iovss}
N 720 -420 1220 -420 {lab=pad}
N 1220 -860 1220 -420 {lab=pad}
N 1590 -490 1590 -470 {lab=vss}
N 1590 -410 1590 -390 {lab=sub!}
N 1790 -490 1790 -470 {lab=iovss}
N 1790 -410 1790 -390 {lab=sub!}
N 980 -860 1220 -860 {lab=pad}
N 1220 -860 1450 -860 {lab=pad}
N 1450 -860 1730 -860 {lab=pad}
N 280 -1140 660 -1140 {lab=iovdd}
N 660 -1140 980 -1140 {lab=iovdd}
N 980 -1140 1450 -1140 {lab=iovdd}
N 280 -1100 580 -1100 {lab=vdd}
N 280 -300 480 -300 {lab=vss}
N 280 -260 560 -260 {lab=iovss}
N 560 -260 980 -260 {lab=iovss}
N 980 -260 1450 -260 {lab=iovss}
C {devices/iopin.sym} 1730 -860 0 0 {name=p4 lab=pad}
C {devices/ipin.sym} 280 -780 0 0 {name=p1 lab=c2p}
C {devices/opin.sym} 280 -420 2 0 {name=p3 lab=p2c}
C {devices/ipin.sym} 280 -980 0 0 {name=p2 lab=c2p_en}
C {devices/iopin.sym} 280 -1100 2 0 {name=p6 lab=vdd}
C {devices/iopin.sym} 280 -300 2 0 {name=p7 lab=vss}
C {devices/iopin.sym} 280 -1140 2 0 {name=p5 lab=iovdd}
C {devices/iopin.sym} 280 -260 2 0 {name=p8 lab=iovss}
C {sg13g2_GateDecode.sym} 440 -680 0 0 {name=X2}
C {devices/lab_pin.sym} 580 -640 0 0 {name=l1 sig_type=std_logic lab=vss}
C {sg13g2_Clamp_N15N15D.sym} 900 -680 0 0 {name=X3}
C {sg13g2_Clamp_P15N15D.sym} 900 -920 0 0 {name=X0}
C {devices/lab_pin.sym} 920 -880 0 0 {name=l2 sig_type=std_logic lab=iovss}
C {sg13g2_DCPDiode.sym} 1390 -900 0 0 {name=X1}
C {sg13g2_DCNDiode.sym} 1390 -700 0 0 {name=X5}
C {devices/lab_pin.sym} 1350 -920 0 0 {name=l3 sig_type=std_logic lab=iovss}
C {devices/lab_pin.sym} 1350 -800 0 0 {name=l4 sig_type=std_logic lab=iovdd}
C {sg13g2_LevelDown.sym} 700 -360 0 1 {name=X4}
C {devices/lab_pin.sym} 480 -520 0 0 {name=l5 sig_type=std_logic lab=vdd}
C {devices/lab_pin.sym} 560 -520 0 0 {name=l6 sig_type=std_logic lab=iovdd}
C {ptap1.sym} 1590 -440 0 0 {name=R0 model=ptap1 w=4.375e-6 l=4.375e-6}
C {devices/lab_pin.sym} 1590 -490 0 0 {name=l7 sig_type=std_logic lab=vss}
C {devices/lab_pin.sym} 1590 -390 0 0 {name=l8 sig_type=std_logic lab=sub!}
C {ptap1.sym} 1790 -440 0 0 {name=R1 model=ptap1 w=65.675e-6 l=65.675e-6}
C {devices/lab_pin.sym} 1790 -490 0 0 {name=l9 sig_type=std_logic lab=iovss}
C {devices/lab_pin.sym} 1790 -390 0 0 {name=l10 sig_type=std_logic lab=sub!}
C {devices/title.sym} 160 0 0 0 {name=l0 author="IHP PDK AUTHORS"}
