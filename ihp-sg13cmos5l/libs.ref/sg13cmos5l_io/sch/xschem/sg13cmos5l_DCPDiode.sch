v {xschem version=3.4.7 file_version=1.2}
G {}
K {}
V {}
S {}
E {}
P 4 5 500 -440 960 -440 960 -300 500 -300 500 -440 {dash=8}
P 4 5 980 -440 1200 -440 1200 -300 980 -300 980 -440 {dash=8}
T {Diodes, in parallel} 500 -464 0 0 0.25 0.25 {}
T {Guard ring tie} 980 -464 0 0 0.25 0.25 {}
T {-) sg13cmos5l_DCPDiode: two P+ diodes in N-well in parallel, anode to cathode.
-) The guard ring reaches the substrate through its tap.} 260 -140 0 0 0.5 0.5 {}
N 660 -540 660 -420 {lab=cathode}
N 660 -360 660 -240 {lab=anode}
N 860 -540 860 -420 {lab=cathode}
N 860 -360 860 -240 {lab=anode}
N 1100 -500 1100 -420 {lab=guard}
N 1100 -360 1100 -340 {lab=sub!}
N 300 -540 660 -540 {lab=cathode}
N 660 -540 860 -540 {lab=cathode}
N 300 -240 660 -240 {lab=anode}
N 660 -240 860 -240 {lab=anode}
C {devices/iopin.sym} 300 -240 2 0 {name=p3 lab=anode}
C {devices/iopin.sym} 300 -540 2 0 {name=p2 lab=cathode}
C {devices/iopin.sym} 1100 -500 2 0 {name=p1 lab=guard}
C {dpantenna.sym} 660 -390 0 0 {name=D0 model=dpantenna l=27.78u w=1.26u}
C {dpantenna.sym} 860 -390 0 0 {name=D1 model=dpantenna l=27.78u w=1.26u}
C {ptap1.sym} 1100 -390 0 0 {name=R0 model=ptap1 w=5.79e-6 l=5.79e-6}
C {devices/lab_pin.sym} 1100 -340 0 0 {name=l1 sig_type=std_logic lab=sub!}
C {devices/title.sym} 160 0 0 0 {name=l0 author="IHP PDK AUTHORS"}
