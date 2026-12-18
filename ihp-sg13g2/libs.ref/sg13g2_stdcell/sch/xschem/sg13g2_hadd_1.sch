v {xschem version=3.4.7 file_version=1.2
* Copyright 2023 IHP PDK Authors
*
* Licensed under the Apache License, Version 2.0 (the "License");
* you may not use this file except in compliance with the License.
* You may obtain a copy of the License at
*
*     https://www.apache.org/licenses/LICENSE-2.0
*
* Unless required by applicable law or agreed to in writing, software
* distributed under the License is distributed on an "AS IS" BASIS,
* WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
* See the License for the specific language governing permissions and
* limitations under the License.
}

G {}
K {}
V {}
S {}
E {}
N 300 180 300 460 {}
N 300 40 300 120 {}
N 190 150 260 150 {}
N 560 180 560 460 {}
N 560 40 560 120 {}
N 450 150 520 150 {}
N 300 460 300 570 {}
N 300 630 300 770 {}
N 190 600 260 600 {}
N 300 830 300 900 {}
N 190 800 260 800 {}
N 1200 290 1200 460 {}
N 1200 40 1200 230 {}
N 1090 260 1160 260 {}
N 1600 180 1600 360 {}
N 1600 40 1600 120 {}
N 1490 150 1560 150 {}
N 1600 420 1600 460 {}
N 1490 390 1560 390 {}
N 1200 460 1200 570 {}
N 1200 630 1200 720 {}
N 1090 600 1160 600 {}
N 1200 720 1200 770 {}
N 1200 830 1200 900 {}
N 1090 800 1160 800 {}
N 1460 720 1460 770 {}
N 1460 830 1460 900 {}
N 1350 800 1420 800 {}
N 2100 180 2100 730 {}
N 2100 40 2100 120 {}
N 1990 150 2060 150 {}
N 2100 790 2100 900 {}
N 1990 760 2060 760 {}
N 2500 180 2500 730 {}
N 2500 40 2500 120 {}
N 2390 150 2460 150 {}
N 2500 790 2500 900 {}
N 2390 760 2460 760 {}
N 300 460 560 460 {}
N 2100 40 2500 40 {}
N 2100 900 2500 900 {}
N 1200 460 1600 460 {}
N 1200 720 1460 720 {}
N 300 40 560 40 {}
N 560 40 1200 40 {}
N 1200 40 1600 40 {}
N 300 900 1200 900 {}
N 1200 900 1460 900 {}
N 1600 40 2100 40 {}
N 1460 900 2100 900 {}
C {sg13_lv_pmos.sym} 280 150 0 0 {name=P3 w=840.00n l=130.00n ng=1 model=sg13_lv_pmos m=1}
C {devices/lab_wire.sym} 190 150 0 0 {name=l1 sig_type=std_logic lab=B}
C {devices/lab_wire.sym} 300 150 0 0 {name=l2 sig_type=std_logic lab=VDD hide=true}
C {sg13_lv_pmos.sym} 540 150 0 0 {name=P4 w=840.00n l=130.00n ng=1 model=sg13_lv_pmos m=1}
C {devices/lab_wire.sym} 450 150 0 0 {name=l3 sig_type=std_logic lab=A}
C {devices/lab_wire.sym} 560 150 0 0 {name=l4 sig_type=std_logic lab=VDD hide=true}
C {sg13_lv_nmos.sym} 280 600 0 0 {name=N2 w=640.00n l=130.00n ng=1 model=sg13_lv_nmos m=1}
C {devices/lab_wire.sym} 190 600 0 0 {name=l5 sig_type=std_logic lab=B}
C {devices/lab_wire.sym} 300 600 0 0 {name=l6 sig_type=std_logic lab=VSS hide=true}
C {sg13_lv_nmos.sym} 280 800 0 0 {name=N1 w=640.00n l=130.00n ng=1 model=sg13_lv_nmos m=1}
C {devices/lab_wire.sym} 190 800 0 0 {name=l7 sig_type=std_logic lab=A}
C {devices/lab_wire.sym} 300 800 0 0 {name=l8 sig_type=std_logic lab=VSS hide=true}
C {sg13_lv_pmos.sym} 1180 260 0 0 {name=P0 w=1120.00n l=130.00n ng=1 model=sg13_lv_pmos m=1}
C {devices/lab_wire.sym} 1090 260 0 0 {name=l9 sig_type=std_logic lab=AB_N}
C {devices/lab_wire.sym} 1200 260 0 0 {name=l10 sig_type=std_logic lab=VDD hide=true}
C {sg13_lv_pmos.sym} 1580 150 0 0 {name=P2 w=1120.00n l=130.00n ng=1 model=sg13_lv_pmos m=1}
C {devices/lab_wire.sym} 1490 150 0 0 {name=l11 sig_type=std_logic lab=A}
C {devices/lab_wire.sym} 1600 150 0 0 {name=l12 sig_type=std_logic lab=VDD hide=true}
C {sg13_lv_pmos.sym} 1580 390 0 0 {name=P1 w=1120.00n l=130.00n ng=1 model=sg13_lv_pmos m=1}
C {devices/lab_wire.sym} 1490 390 0 0 {name=l13 sig_type=std_logic lab=B}
C {devices/lab_wire.sym} 1600 390 0 0 {name=l14 sig_type=std_logic lab=VDD hide=true}
C {sg13_lv_nmos.sym} 1180 600 0 0 {name=N0 w=740.00n l=130.00n ng=1 model=sg13_lv_nmos m=1}
C {devices/lab_wire.sym} 1090 600 0 0 {name=l15 sig_type=std_logic lab=AB_N}
C {devices/lab_wire.sym} 1200 600 0 0 {name=l16 sig_type=std_logic lab=VSS hide=true}
C {sg13_lv_nmos.sym} 1180 800 0 0 {name=N3 w=740.00n l=130.00n ng=1 model=sg13_lv_nmos m=1}
C {devices/lab_wire.sym} 1090 800 0 0 {name=l17 sig_type=std_logic lab=B}
C {devices/lab_wire.sym} 1200 800 0 0 {name=l18 sig_type=std_logic lab=VSS hide=true}
C {sg13_lv_nmos.sym} 1440 800 0 0 {name=N4 w=740.00n l=130.00n ng=1 model=sg13_lv_nmos m=1}
C {devices/lab_wire.sym} 1350 800 0 0 {name=l19 sig_type=std_logic lab=A}
C {devices/lab_wire.sym} 1460 800 0 0 {name=l20 sig_type=std_logic lab=VSS hide=true}
C {sg13_lv_pmos.sym} 2080 150 0 0 {name=P5 w=1120.00n l=130.00n ng=1 model=sg13_lv_pmos m=1}
C {devices/lab_wire.sym} 1990 150 0 0 {name=l21 sig_type=std_logic lab=SN}
C {devices/lab_wire.sym} 2100 150 0 0 {name=l22 sig_type=std_logic lab=VDD hide=true}
C {sg13_lv_nmos.sym} 2080 760 0 0 {name=N5 w=740.00n l=130.00n ng=1 model=sg13_lv_nmos m=1}
C {devices/lab_wire.sym} 1990 760 0 0 {name=l23 sig_type=std_logic lab=SN}
C {devices/lab_wire.sym} 2100 760 0 0 {name=l24 sig_type=std_logic lab=VSS hide=true}
C {sg13_lv_pmos.sym} 2480 150 0 0 {name=P6 w=1120.00n l=130.00n ng=1 model=sg13_lv_pmos m=1}
C {devices/lab_wire.sym} 2390 150 0 0 {name=l25 sig_type=std_logic lab=AB_N}
C {devices/lab_wire.sym} 2500 150 0 0 {name=l26 sig_type=std_logic lab=VDD hide=true}
C {sg13_lv_nmos.sym} 2480 760 0 0 {name=N6 w=740.00n l=130.00n ng=1 model=sg13_lv_nmos m=1}
C {devices/lab_wire.sym} 2390 760 0 0 {name=l27 sig_type=std_logic lab=AB_N}
C {devices/lab_wire.sym} 2500 760 0 0 {name=l28 sig_type=std_logic lab=VSS hide=true}
C {devices/lab_wire.sym} 300 460 0 0 {name=l29 sig_type=std_logic lab=AB_N}
C {devices/lab_wire.sym} 300 40 0 0 {name=l30 sig_type=std_logic lab=VDD}
C {devices/lab_wire.sym} 300 720 0 0 {name=l31 sig_type=std_logic lab=XNOR_net2 hide=true}
C {devices/lab_wire.sym} 300 900 0 0 {name=l32 sig_type=std_logic lab=VSS}
C {devices/lab_wire.sym} 1200 460 0 0 {name=l33 sig_type=std_logic lab=SN}
C {devices/lab_wire.sym} 1600 300 0 0 {name=l34 sig_type=std_logic lab=XNOR_net4 hide=true}
C {devices/lab_wire.sym} 1200 720 0 0 {name=l35 sig_type=std_logic lab=XNOR_net3 hide=true}
C {devices/lab_wire.sym} 2100 460 0 0 {name=l36 sig_type=std_logic lab=SUM}
C {devices/lab_wire.sym} 2500 460 0 0 {name=l37 sig_type=std_logic lab=COUT}
C {devices/opin.sym} 1300 -60 0 0 {name=p6 lab=COUT}
C {devices/opin.sym} 1060 -60 0 0 {name=p5 lab=SUM}
C {devices/ipin.sym} 100 -60 0 0 {name=p1 lab=A}
C {devices/ipin.sym} 340 -60 0 0 {name=p2 lab=B}
C {devices/lab_pin.sym} 580 -60 0 0 {name=p3 sig_type=std_logic lab=VDD}
C {devices/lab_pin.sym} 820 -60 0 0 {name=p4 sig_type=std_logic lab=VSS}
C {devices/title-2.sym} -420 1720 0 0 {name=l_frame author="IHP PDK AUTHORS"}
