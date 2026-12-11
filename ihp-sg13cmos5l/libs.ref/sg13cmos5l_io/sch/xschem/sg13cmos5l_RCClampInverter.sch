v {xschem version=3.4.6 file_version=1.2}
G {}
K {}
V {}
S {}
E {}
P 4 5 430 -850 880 -850 880 -550 430 -550 430 -850 {dash=8}
P 4 5 950 -850 1430 -850 1430 -550 950 -550 950 -850 {dash=8}
P 4 5 1470 -360 1680 -360 1680 -220 1470 -220 1470 -360 {dash=8}
T {MOS capacitors} 430 -874 0 0 0.25 0.25 {}
T {Inverter} 950 -874 0 0 0.25 0.25 {}
T {Substrate tie} 1470 -384 0 0 0.25 0.25 {}
T {-) sg13cmos5l_RCClampInverter: the inverter of the RC trigger, out is the inverse of in.
-) The NMOS with drain and source on iovss are capacitors from in to iovss: the C of the RC trigger.} 240 -140 0 0 0.5 0.5 {}
N 1020 -800 1100 -800 {lab=supply}
N 1100 -960 1100 -800 {lab=supply}
N 1020 -960 1020 -830 {lab=supply}
N 1020 -600 1100 -600 {lab=sub!}
N 1020 -570 1020 -400 {lab=iovss}
N 1020 -700 1020 -630 {lab=out}
N 1280 -600 1360 -600 {lab=sub!}
N 1280 -570 1280 -400 {lab=iovss}
N 1280 -700 1280 -630 {lab=out}
N 1020 -770 1020 -700 {lab=out}
N 1020 -700 1280 -700 {lab=out}
N 1280 -700 1580 -700 {lab=out}
N 940 -800 980 -800 {lab=in}
N 940 -600 980 -600 {lab=in}
N 1220 -600 1240 -600 {lab=in}
N 1220 -600 1220 -480 {lab=in}
N 940 -480 1220 -480 {lab=in}
N 940 -800 940 -700 {lab=in}
N 940 -700 940 -600 {lab=in}
N 940 -600 940 -480 {lab=in}
N 720 -600 800 -600 {lab=sub!}
N 800 -570 800 -400 {lab=iovss}
N 800 -650 800 -630 {lab=iovss}
N 840 -600 860 -600 {lab=in}
N 860 -700 860 -600 {lab=in}
N 500 -600 580 -600 {lab=sub!}
N 580 -570 580 -400 {lab=iovss}
N 580 -650 580 -630 {lab=iovss}
N 620 -600 640 -600 {lab=in}
N 640 -700 640 -600 {lab=in}
N 280 -700 640 -700 {lab=in}
N 640 -700 860 -700 {lab=in}
N 860 -700 940 -700 {lab=in}
N 1580 -400 1580 -340 {lab=iovss}
N 1580 -280 1580 -260 {lab=sub!}
N 280 -960 1020 -960 {lab=supply}
N 1020 -960 1100 -960 {lab=supply}
N 280 -400 580 -400 {lab=iovss}
N 580 -400 800 -400 {lab=iovss}
N 800 -400 1020 -400 {lab=iovss}
N 1020 -400 1280 -400 {lab=iovss}
N 1280 -400 1580 -400 {lab=iovss}
C {devices/opin.sym} 1580 -700 0 0 {name=p1 lab=out}
C {devices/ipin.sym} 280 -700 0 0 {name=p2 lab=in}
C {devices/iopin.sym} 280 -400 2 0 {name=p4 lab=iovss}
C {devices/iopin.sym} 280 -960 2 0 {name=p3 lab=supply}
C {sg13_hv_pmos.sym} 1000 -800 0 0 {name=P0 model=sg13_hv_pmos w=350u l=0.5u ng=50 m=1 mm_ok=1}
C {sg13_hv_nmos.sym} 1000 -600 0 0 {name=N2 model=sg13_hv_nmos w=54u l=0.5u ng=6 m=1 mm_ok=1}
C {devices/lab_pin.sym} 1100 -600 0 1 {name=l1 sig_type=std_logic lab=sub!}
C {sg13_hv_nmos.sym} 1260 -600 0 0 {name=N3 model=sg13_hv_nmos w=54u l=0.5u ng=6 m=1 mm_ok=1}
C {devices/lab_pin.sym} 1360 -600 0 1 {name=l2 sig_type=std_logic lab=sub!}
C {sg13_hv_nmos.sym} 820 -600 0 1 {name=N0 model=sg13_hv_nmos w=63u l=9.5u ng=7 m=1 mm_ok=1}
C {devices/lab_pin.sym} 720 -600 0 0 {name=l3 sig_type=std_logic lab=sub!}
C {devices/lab_pin.sym} 800 -650 0 0 {name=l4 sig_type=std_logic lab=iovss}
C {sg13_hv_nmos.sym} 600 -600 0 1 {name=N1 model=sg13_hv_nmos w=63u l=9.5u ng=7 m=1 mm_ok=1}
C {devices/lab_pin.sym} 500 -600 0 0 {name=l5 sig_type=std_logic lab=sub!}
C {devices/lab_pin.sym} 580 -650 0 0 {name=l6 sig_type=std_logic lab=iovss}
C {ptap1.sym} 1580 -310 0 0 {name=R0 model=ptap1 w=8.305e-6 l=8.305e-6}
C {devices/lab_pin.sym} 1580 -260 0 0 {name=l7 sig_type=std_logic lab=sub!}
C {devices/title.sym} 160 0 0 0 {name=l0 author="IHP PDK AUTHORS"}
