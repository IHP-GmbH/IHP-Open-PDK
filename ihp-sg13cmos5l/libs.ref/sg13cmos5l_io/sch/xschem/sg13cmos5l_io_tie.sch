v {xschem version=3.4.7 file_version=1.2}
G {}
K {}
V {}
S {}
E {}
P 4 5 470 -400 680 -400 680 -260 470 -260 470 -400 {dash=8}
T {Substrate tie} 470 -424 0 0 0.25 0.25 {}
T {-) sg13cmos5l_io_tie: substrate tie of the IO logic.
-) vss reaches the substrate through its tap.
-) vdd passes through the cell.} 220 -180 0 0 0.5 0.5 {}
N 580 -500 580 -380 {lab=vss}
N 580 -320 580 -300 {lab=sub!}
N 260 -660 300 -660 {lab=vdd}
N 260 -500 580 -500 {lab=vss}
C {devices/iopin.sym} 260 -660 2 0 {name=p2 lab=vdd}
C {devices/iopin.sym} 260 -500 2 0 {name=p3 lab=vss}
C {ptap1.sym} 580 -350 0 0 {name=R0 model=ptap1 w=0.79e-6 l=0.79e-6}
C {devices/lab_pin.sym} 580 -300 0 0 {name=l1 sig_type=std_logic lab=sub!}
C {devices/noconn.sym} 300 -660 2 0 {name=p1}
C {devices/title.sym} 160 0 0 0 {name=l0 author="IHP PDK AUTHORS"}
