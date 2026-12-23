v {xschem version=3.4.7 file_version=1.2}
G {}
K {}
V {}
S {}
E {}
P 4 5 480 -400 900 -400 900 -260 480 -260 480 -400 {dash=8}
T {Substrate ties} 480 -424 0 0 0.25 0.25 {}
T {-) sg13cmos5l_Filler400: filler cell.
-) iovss and vss reach the substrate through their taps.
-) iovdd and vdd pass through the cell.} 240 -180 0 0 0.5 0.5 {}
N 600 -460 600 -380 {lab=iovss}
N 600 -320 600 -300 {lab=sub!}
N 800 -500 800 -380 {lab=vss}
N 800 -320 800 -300 {lab=sub!}
N 280 -660 320 -660 {lab=iovdd}
N 280 -620 320 -620 {lab=vdd}
N 280 -500 800 -500 {lab=vss}
N 280 -460 600 -460 {lab=iovss}
C {devices/iopin.sym} 280 -620 2 0 {name=p4 lab=vdd}
C {devices/iopin.sym} 280 -500 2 0 {name=p5 lab=vss}
C {devices/iopin.sym} 280 -660 2 0 {name=p3 lab=iovdd}
C {devices/iopin.sym} 280 -460 2 0 {name=p6 lab=iovss}
C {ptap1.sym} 600 -350 0 0 {name=R0 model=ptap1 w=10.685e-6 l=10.685e-6}
C {devices/lab_pin.sym} 600 -300 0 0 {name=l1 sig_type=std_logic lab=sub!}
C {ptap1.sym} 800 -350 0 0 {name=R1 model=ptap1 w=0.825e-6 l=0.825e-6}
C {devices/lab_pin.sym} 800 -300 0 0 {name=l2 sig_type=std_logic lab=sub!}
C {devices/noconn.sym} 320 -660 2 0 {name=p1}
C {devices/noconn.sym} 320 -620 2 0 {name=p2}
C {devices/title.sym} 160 0 0 0 {name=l0 author="IHP PDK AUTHORS"}
