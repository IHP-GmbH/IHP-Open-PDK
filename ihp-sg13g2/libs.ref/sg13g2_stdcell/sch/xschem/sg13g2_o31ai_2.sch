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
N -100 60 -20 60 {lab=A3}
N -100 180 -20 180 {lab=A2}
N -100 300 -20 300 {lab=A1}
N -100 540 -20 540 {lab=A1}
N -100 660 -20 660 {lab=B1}
N 20 0 20 30 {lab=VDD}
N 20 0 280 0 {lab=VDD}
N 20 60 30 60 {lab=VDD}
N 20 90 20 120 {lab=net3}
N 20 120 20 150 {lab=net3}
N 20 120 100 120 {lab=net3}
N 20 180 30 180 {lab=VDD}
N 20 210 20 240 {lab=net2}
N 20 240 20 270 {lab=net2}
N 20 240 100 240 {lab=net2}
N 20 300 30 300 {lab=VDD}
N 20 330 20 420 {lab=Y}
N 20 420 20 510 {lab=Y}
N 20 420 280 420 {lab=Y}
N 20 540 30 540 {lab=VSS}
N 20 570 20 600 {lab=net1}
N 20 600 20 630 {lab=net1}
N 20 600 280 600 {lab=net1}
N 20 660 30 660 {lab=VSS}
N 20 690 20 720 {lab=VSS}
N 20 720 780 720 {lab=VSS}
N 30 20 30 60 {lab=VDD}
N 30 20 100 20 {lab=VDD}
N 30 140 30 180 {lab=VDD}
N 30 140 100 140 {lab=VDD}
N 30 260 30 300 {lab=VDD}
N 30 260 100 260 {lab=VDD}
N 30 500 30 540 {lab=VSS}
N 30 500 100 500 {lab=VSS}
N 30 620 30 660 {lab=VSS}
N 30 620 100 620 {lab=VSS}
N 160 60 240 60 {lab=B1}
N 160 540 240 540 {lab=A2}
N 280 0 280 30 {lab=VDD}
N 280 0 780 0 {lab=VDD}
N 280 60 290 60 {lab=VDD}
N 280 90 280 420 {lab=Y}
N 280 420 280 510 {lab=Y}
N 280 420 540 420 {lab=Y}
N 280 540 290 540 {lab=VSS}
N 280 570 280 600 {lab=net1}
N 280 600 540 600 {lab=net1}
N 290 20 290 60 {lab=VDD}
N 290 20 360 20 {lab=VDD}
N 290 500 290 540 {lab=VSS}
N 290 500 360 500 {lab=VSS}
N 420 540 500 540 {lab=A3}
N 540 420 540 510 {lab=Y}
N 540 420 780 420 {lab=Y}
N 540 540 550 540 {lab=VSS}
N 540 570 540 600 {lab=net1}
N 540 600 620 600 {lab=net1}
N 550 500 550 540 {lab=VSS}
N 550 500 620 500 {lab=VSS}
C {devices/lab_wire.sym} 100 120 0 0 {name=l0 sig_type=std_logic lab=net3}
C {devices/lab_wire.sym} 100 240 0 0 {name=l1 sig_type=std_logic lab=net2}
C {devices/lab_wire.sym} 620 600 0 0 {name=l2 sig_type=std_logic lab=net1}
C {devices/lab_wire.sym} 100 500 0 0 {name=l3 sig_type=std_logic lab=VSS}
C {devices/lab_wire.sym} -100 540 0 0 {name=l4 sig_type=std_logic lab=A1}
C {sg13_lv_nmos.sym} 0 540 0 0 {name=N0 w=1.48u l=130.00n ng=2 model=sg13_lv_nmos m=1}
C {devices/lab_wire.sym} 360 500 0 0 {name=l6 sig_type=std_logic lab=VSS}
C {devices/lab_wire.sym} 160 540 0 0 {name=l7 sig_type=std_logic lab=A2}
C {sg13_lv_nmos.sym} 260 540 0 0 {name=N1 w=1.48u l=130.00n ng=2 model=sg13_lv_nmos m=1}
C {devices/lab_wire.sym} 620 500 0 0 {name=l9 sig_type=std_logic lab=VSS}
C {devices/lab_wire.sym} 420 540 0 0 {name=l10 sig_type=std_logic lab=A3}
C {sg13_lv_nmos.sym} 520 540 0 0 {name=N2 w=1.48u l=130.00n ng=2 model=sg13_lv_nmos m=1}
C {devices/lab_wire.sym} 100 620 0 0 {name=l12 sig_type=std_logic lab=VSS}
C {sg13_lv_nmos.sym} 0 660 0 0 {name=N3 w=1.48u l=130.00n ng=2 model=sg13_lv_nmos m=1}
C {devices/lab_wire.sym} 100 260 0 0 {name=l15 sig_type=std_logic lab=VDD}
C {sg13_lv_pmos.sym} 0 300 0 0 {name=P0 w=2.24u l=130.00n ng=2 model=sg13_lv_pmos m=1}
C {devices/lab_wire.sym} 100 140 0 0 {name=l18 sig_type=std_logic lab=VDD}
C {sg13_lv_pmos.sym} 0 180 0 0 {name=P1 w=2.24u l=130.00n ng=2 model=sg13_lv_pmos m=1}
C {devices/lab_wire.sym} 100 20 0 0 {name=l21 sig_type=std_logic lab=VDD}
C {sg13_lv_pmos.sym} 0 60 0 0 {name=P2 w=2.24u l=130.00n ng=2 model=sg13_lv_pmos m=1}
C {devices/lab_wire.sym} 360 20 0 0 {name=l24 sig_type=std_logic lab=VDD}
C {devices/lab_wire.sym} 160 60 0 0 {name=l25 sig_type=std_logic lab=B1}
C {sg13_lv_pmos.sym} 260 60 0 0 {name=P3 w=2.24u l=130.00n ng=2 model=sg13_lv_pmos m=1}
C {devices/opin.sym} 780 420 0 0 {name=p1 lab=Y}
C {devices/ipin.sym} -100 300 0 0 {name=p2 lab=A1}
C {devices/ipin.sym} -100 180 0 0 {name=p3 lab=A2}
C {devices/ipin.sym} -100 60 0 0 {name=p4 lab=A3}
C {devices/ipin.sym} -100 660 0 0 {name=p5 lab=B1}
C {devices/lab_pin.sym} 780 0 0 1 {name=p6 sig_type=std_logic lab=VDD}
C {devices/lab_pin.sym} 780 720 0 1 {name=p7 sig_type=std_logic lab=VSS}
C {devices/title-3.sym} -980 1320 0 0 {name=l_frame author="IHP PDK AUTHORS"}
