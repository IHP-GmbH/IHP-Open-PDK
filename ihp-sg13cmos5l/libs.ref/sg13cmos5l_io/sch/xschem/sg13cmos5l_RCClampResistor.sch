v {xschem version=3.4.6 file_version=1.2}
G {}
K {}
V {}
S {}
E {}
P 4 5 440 -830 1500 -830 1500 -230 440 -230 440 -830 {dash=8}
T {26 resistors in series} 440 -854 0 0 0.25 0.25 {}
T {-) sg13cmos5l_RCClampResistor: 26 rppd resistors in series from pin1 to pin2, 5.24 kOhm each, 136 kOhm in total.
-) It is the R of the RC trigger in the supply pads.} 220 -140 0 0 0.5 0.5 {}
N 260 -880 620 -880 {lab=pin1}
N 620 -880 620 -810 {lab=pin1}
N 620 -750 620 -730 {lab=#net1}
N 620 -670 620 -650 {lab=#net2}
N 620 -590 620 -570 {lab=#net3}
N 620 -510 620 -490 {lab=#net4}
N 620 -430 620 -410 {lab=#net5}
N 620 -350 620 -330 {lab=#net6}
N 620 -270 620 -250 {lab=#net7}
N 620 -250 770 -250 {lab=#net7}
N 770 -880 770 -250 {lab=#net7}
N 770 -880 860 -880 {lab=#net7}
N 860 -880 860 -810 {lab=#net7}
N 860 -750 860 -730 {lab=#net8}
N 860 -670 860 -650 {lab=#net9}
N 860 -590 860 -570 {lab=#net10}
N 860 -510 860 -490 {lab=#net11}
N 860 -430 860 -410 {lab=#net12}
N 860 -350 860 -330 {lab=#net13}
N 860 -270 860 -250 {lab=#net14}
N 860 -250 1010 -250 {lab=#net14}
N 1010 -880 1010 -250 {lab=#net14}
N 1010 -880 1100 -880 {lab=#net14}
N 1100 -880 1100 -810 {lab=#net14}
N 1100 -750 1100 -730 {lab=#net15}
N 1100 -670 1100 -650 {lab=#net16}
N 1100 -590 1100 -570 {lab=#net17}
N 1100 -510 1100 -490 {lab=#net18}
N 1100 -430 1100 -410 {lab=#net19}
N 1100 -350 1100 -330 {lab=#net20}
N 1100 -270 1100 -250 {lab=#net21}
N 1100 -250 1250 -250 {lab=#net21}
N 1250 -880 1250 -250 {lab=#net21}
N 1250 -880 1340 -880 {lab=#net21}
N 1340 -880 1340 -810 {lab=#net21}
N 1340 -750 1340 -730 {lab=#net22}
N 1340 -670 1340 -650 {lab=#net23}
N 1340 -590 1340 -570 {lab=#net24}
N 1340 -510 1340 -490 {lab=#net25}
N 1340 -430 1340 -410 {lab=pin2}
N 1340 -410 1540 -410 {lab=pin2}
C {devices/iopin.sym} 260 -880 2 0 {name=p1 lab=pin1}
C {devices/iopin.sym} 1540 -410 0 0 {name=p2 lab=pin2}
C {rppd.sym} 620 -780 0 0 {name=R0 body=sub! model=rppd w=1e-6 l=20e-6 m=1 b=0 mm_ok=1}
C {rppd.sym} 620 -700 0 0 {name=R1 body=sub! model=rppd w=1e-6 l=20e-6 m=1 b=0 mm_ok=1}
C {rppd.sym} 620 -620 0 0 {name=R2 body=sub! model=rppd w=1e-6 l=20e-6 m=1 b=0 mm_ok=1}
C {rppd.sym} 620 -540 0 0 {name=R3 body=sub! model=rppd w=1e-6 l=20e-6 m=1 b=0 mm_ok=1}
C {rppd.sym} 620 -460 0 0 {name=R4 body=sub! model=rppd w=1e-6 l=20e-6 m=1 b=0 mm_ok=1}
C {rppd.sym} 620 -380 0 0 {name=R5 body=sub! model=rppd w=1e-6 l=20e-6 m=1 b=0 mm_ok=1}
C {rppd.sym} 620 -300 0 0 {name=R6 body=sub! model=rppd w=1e-6 l=20e-6 m=1 b=0 mm_ok=1}
C {rppd.sym} 860 -780 0 0 {name=R7 body=sub! model=rppd w=1e-6 l=20e-6 m=1 b=0 mm_ok=1}
C {rppd.sym} 860 -700 0 0 {name=R8 body=sub! model=rppd w=1e-6 l=20e-6 m=1 b=0 mm_ok=1}
C {rppd.sym} 860 -620 0 0 {name=R9 body=sub! model=rppd w=1e-6 l=20e-6 m=1 b=0 mm_ok=1}
C {rppd.sym} 860 -540 0 0 {name=R10 body=sub! model=rppd w=1e-6 l=20e-6 m=1 b=0 mm_ok=1}
C {rppd.sym} 860 -460 0 0 {name=R11 body=sub! model=rppd w=1e-6 l=20e-6 m=1 b=0 mm_ok=1}
C {rppd.sym} 860 -380 0 0 {name=R12 body=sub! model=rppd w=1e-6 l=20e-6 m=1 b=0 mm_ok=1}
C {rppd.sym} 860 -300 0 0 {name=R13 body=sub! model=rppd w=1e-6 l=20e-6 m=1 b=0 mm_ok=1}
C {rppd.sym} 1100 -780 0 0 {name=R14 body=sub! model=rppd w=1e-6 l=20e-6 m=1 b=0 mm_ok=1}
C {rppd.sym} 1100 -700 0 0 {name=R15 body=sub! model=rppd w=1e-6 l=20e-6 m=1 b=0 mm_ok=1}
C {rppd.sym} 1100 -620 0 0 {name=R16 body=sub! model=rppd w=1e-6 l=20e-6 m=1 b=0 mm_ok=1}
C {rppd.sym} 1100 -540 0 0 {name=R17 body=sub! model=rppd w=1e-6 l=20e-6 m=1 b=0 mm_ok=1}
C {rppd.sym} 1100 -460 0 0 {name=R18 body=sub! model=rppd w=1e-6 l=20e-6 m=1 b=0 mm_ok=1}
C {rppd.sym} 1100 -380 0 0 {name=R19 body=sub! model=rppd w=1e-6 l=20e-6 m=1 b=0 mm_ok=1}
C {rppd.sym} 1100 -300 0 0 {name=R20 body=sub! model=rppd w=1e-6 l=20e-6 m=1 b=0 mm_ok=1}
C {rppd.sym} 1340 -780 0 0 {name=R21 body=sub! model=rppd w=1e-6 l=20e-6 m=1 b=0 mm_ok=1}
C {rppd.sym} 1340 -700 0 0 {name=R22 body=sub! model=rppd w=1e-6 l=20e-6 m=1 b=0 mm_ok=1}
C {rppd.sym} 1340 -620 0 0 {name=R23 body=sub! model=rppd w=1e-6 l=20e-6 m=1 b=0 mm_ok=1}
C {rppd.sym} 1340 -540 0 0 {name=R24 body=sub! model=rppd w=1e-6 l=20e-6 m=1 b=0 mm_ok=1}
C {rppd.sym} 1340 -460 0 0 {name=R25 body=sub! model=rppd w=1e-6 l=20e-6 m=1 b=0 mm_ok=1}
C {devices/title.sym} 160 0 0 0 {name=l0 author="IHP PDK AUTHORS"}
