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
N 140 530 160 530 {}
N 280 240 280 370 {}
N -20 -30 -20 10 {}
N -140 -30 -140 10 {}
N -180 40 -180 520 {}
N 170 -80 170 0 {}
N -100 -30 -20 -30 {}
N 280 -80 280 -20 {}
N -20 240 -20 390 {}
N 160 530 160 600 {}
N 280 240 330 240 {}
N 280 -80 300 -80 {}
N 280 400 300 400 {}
N 240 10 240 240 {}
N 150 130 150 170 {}
N 160 600 280 600 {}
N 170 -80 280 -80 {}
N -220 40 -180 40 {}
N 0 600 140 600 {}
N -100 -80 -100 -30 {}
N 90 530 100 530 {}
N -180 520 -60 520 {}
N -20 600 0 600 {}
N 150 0 170 0 {}
N 280 530 300 530 {}
N 140 470 140 500 {}
N 280 560 280 600 {}
N 150 100 170 100 {}
N 150 -80 150 -30 {}
N 150 170 280 170 {}
N -140 100 -20 100 {}
N 280 430 280 470 {}
N 140 470 280 470 {}
N 280 600 300 600 {}
N -20 550 -20 600 {}
N 140 600 160 600 {}
N 0 520 0 600 {}
N 280 10 300 10 {}
N -60 40 -60 420 {}
N 300 400 300 530 {}
N 280 40 280 170 {}
N 280 470 280 500 {}
N -140 -30 -100 -30 {}
N -20 240 240 240 {}
N 100 100 110 100 {}
N 100 0 110 0 {}
N -100 -80 150 -80 {}
N 140 560 140 600 {}
N -360 600 -20 600 {}
N -20 520 0 520 {}
N -20 420 0 420 {}
N 170 0 170 100 {}
N 300 -80 300 10 {}
N 300 530 300 600 {}
N 240 240 240 400 {}
N 280 170 280 240 {}
N 150 30 150 70 {}
N -360 -80 -100 -80 {}
N -140 70 -140 100 {}
N 150 -80 170 -80 {}
N -20 100 -20 240 {}
N -20 70 -20 100 {}
N -100 420 -60 420 {}
N 0 420 0 520 {}
N -20 450 -20 490 {}
N -140 40 -80 40 {}
N -20 40 80 40 {}
C {devices/opin.sym} 330 240 0 0 {name=p1 lab=Y}
C {devices/ipin.sym} -220 40 0 0 {name=p2 lab=A}
C {devices/ipin.sym} -100 420 0 0 {name=p3 lab=B}
C {devices/lab_pin.sym} -360 -80 0 0 {name=p4 sig_type=std_logic lab=VDD}
C {devices/lab_pin.sym} -360 600 0 0 {name=p5 sig_type=std_logic lab=VSS}
C {sg13_lv_nmos.sym} -40 420 0 0 {name=N0 w=640.00n l=130.00n ng=1 model=sg13_lv_nmos m=1}
C {sg13_lv_nmos.sym} -40 520 0 0 {name=N1 w=640.00n l=130.00n ng=1 model=sg13_lv_nmos m=1}
C {sg13_lv_nmos.sym} 120 530 0 0 {name=N2 w=1.48u l=130.00n ng=2 model=sg13_lv_nmos m=1}
C {sg13_lv_nmos.sym} 260 400 0 0 {name=N3 w=1.48u l=130.00n ng=2 model=sg13_lv_nmos m=1}
C {sg13_lv_nmos.sym} 260 530 0 0 {name=N4 w=1.48u l=130.00n ng=2 model=sg13_lv_nmos m=1}
C {sg13_lv_pmos.sym} -160 40 0 0 {name=P0 w=840.00n l=130.00n ng=1 model=sg13_lv_pmos m=1}
C {sg13_lv_pmos.sym} -40 40 0 0 {name=P1 w=840.00n l=130.00n ng=1 model=sg13_lv_pmos m=1}
C {sg13_lv_pmos.sym} 130 0 0 0 {name=P2 w=2.24u l=130.00n ng=2 model=sg13_lv_pmos m=1}
C {sg13_lv_pmos.sym} 130 100 0 0 {name=P3 w=2.24u l=130.00n ng=2 model=sg13_lv_pmos m=1}
C {sg13_lv_pmos.sym} 260 10 0 0 {name=P4 w=2.24u l=130.00n ng=2 model=sg13_lv_pmos m=1}
C {devices/lab_wire.sym} 80 40 0 0 {name=l1 sig_type=std_logic lab=VDD}
C {devices/lab_wire.sym} 100 530 0 0 {name=l2 sig_type=std_logic lab=A}
C {devices/lab_wire.sym} -80 40 0 0 {name=l3 sig_type=std_logic lab=VDD}
C {devices/lab_wire.sym} 240 530 0 0 {name=l4 sig_type=std_logic lab=B}
C {devices/lab_wire.sym} 100 100 0 0 {name=l5 sig_type=std_logic lab=B}
C {devices/lab_wire.sym} 100 0 0 0 {name=l6 sig_type=std_logic lab=A}
C {devices/title-3.sym} -1260 1220 0 0 {name=l_frame author="IHP PDK AUTHORS"}
C {devices/lab_wire.sym} 240 125 0 0 {name=l_style_net1 sig_type=std_logic lab=net1}
C {devices/lab_wire.sym} 280 450 0 0 {name=l_style_net3 sig_type=std_logic lab=net3}
C {devices/lab_wire.sym} 150 50 0 0 {name=l_style_net4 sig_type=std_logic lab=net4}
C {devices/lab_wire.sym} -20 470 0 0 {name=l_style_net2 sig_type=std_logic lab=net2}
