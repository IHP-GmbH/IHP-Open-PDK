v {xschem version=3.4.6 file_version=1.2}
G {}
K {}
V {}
S {}
E {}
P 4 5 500 -420 950 -420 950 -310 500 -310 500 -420 {dash=8}
P 4 5 990 -420 1210 -420 1210 -310 990 -310 990 -420 {dash=8}
T {Diodes, in parallel} 500 -444 0 0 0.25 0.25 {}
T {Substrate tie} 990 -444 0 0 0.25 0.25 {}
T {-) sg13cmos5l_DCNDiode: two N+ diodes in parallel, from the substrate to cathode.
-) anode is the substrate contact: it reaches the diodes through the tap.
-) guard only passes through the cell.} 260 -180 0 0 0.5 0.5 {}
N 660 -520 660 -400 {lab=cathode}
N 660 -340 660 -280 {lab=sub!}
N 860 -520 860 -400 {lab=cathode}
N 860 -340 860 -280 {lab=sub!}
N 1100 -480 1100 -400 {lab=anode}
N 1100 -340 1100 -280 {lab=sub!}
N 580 -280 660 -280 {lab=sub!}
N 660 -280 860 -280 {lab=sub!}
N 860 -280 1100 -280 {lab=sub!}
N 300 -520 660 -520 {lab=cathode}
N 660 -520 860 -520 {lab=cathode}
N 300 -560 340 -560 {lab=guard}
C {devices/iopin.sym} 1100 -480 2 0 {name=p2 lab=anode}
C {devices/iopin.sym} 300 -520 2 0 {name=p3 lab=cathode}
C {devices/iopin.sym} 300 -560 2 0 {name=p4 lab=guard}
C {dantenna.sym} 660 -370 0 0 {name=D0 model=dantenna l=27.78u w=1.26u}
C {dantenna.sym} 860 -370 0 0 {name=D1 model=dantenna l=27.78u w=1.26u}
C {ptap1.sym} 1100 -370 0 0 {name=R0 model=ptap1 w=11.885e-6 l=11.885e-6}
C {devices/lab_pin.sym} 580 -280 0 0 {name=l1 sig_type=std_logic lab=sub!}
C {devices/noconn.sym} 340 -560 2 0 {name=p1}
C {devices/title.sym} 160 0 0 0 {name=l0 author="IHP PDK AUTHORS"}
