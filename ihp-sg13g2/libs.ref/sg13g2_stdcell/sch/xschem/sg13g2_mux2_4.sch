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
N 300 -1190 320 -1190 {}
N 300 -1280 300 -1220 {}
N 300 -720 320 -720 {}
N 70 -1280 70 -1220 {}
N -150 -990 -150 -840 {}
N 210 -1070 260 -1070 {}
N 490 -1150 490 -980 {}
N 70 -720 90 -720 {}
N -130 -810 -130 -720 {}
N 530 -1000 600 -1000 {}
N -220 -990 -190 -990 {}
N -320 -1280 -150 -1280 {}
N 70 -1190 90 -1190 {}
N -130 -1280 -130 -1160 {}
N -190 -1160 -190 -990 {}
N 320 -1190 320 -1070 {}
N 530 -840 550 -840 {}
N -330 -720 -150 -720 {}
N 70 -1160 70 -1100 {}
N 90 -1280 90 -1190 {}
N -150 -720 -130 -720 {}
N -150 -780 -150 -720 {}
N -190 -990 -190 -810 {}
N -20 -1070 30 -1070 {}
N -150 -1280 -150 -1190 {}
N 300 -1070 320 -1070 {}
N -150 -990 -70 -990 {}
N 530 -1150 550 -1150 {}
N -20 -1190 30 -1190 {}
N 300 -1040 300 -1000 {}
N -150 -1130 -150 -990 {}
N 530 -1280 550 -1280 {}
N 490 -980 490 -840 {}
N 90 -1190 90 -1070 {}
N 70 -1000 70 -960 {}
N 300 -1000 300 -980 {}
N 70 -1070 90 -1070 {}
N 90 -720 300 -720 {}
N 530 -1280 530 -1180 {}
N 320 -1280 320 -1190 {}
N -150 -1280 -130 -1280 {}
N 300 -1160 300 -1100 {}
N -130 -720 70 -720 {}
N -130 -1280 70 -1280 {}
N 530 -1000 530 -870 {}
N 550 -1280 550 -1150 {}
N 550 -840 550 -720 {}
N 90 -1280 300 -1280 {}
N 530 -1120 530 -1000 {}
N 300 -980 300 -960 {}
N -150 -1160 -130 -1160 {}
N 210 -1190 260 -1190 {}
N -150 -810 -130 -810 {}
N 300 -980 490 -980 {}
N 320 -1280 530 -1280 {}
N 300 -930 320 -930 {}
N 70 -810 90 -810 {}
N 530 -810 530 -720 {}
N 300 -900 300 -840 {}
N 90 -930 90 -810 {}
N 300 -780 300 -720 {}
N 90 -810 90 -720 {}
N 70 -930 90 -930 {}
N 70 -1280 90 -1280 {}
N 320 -930 320 -810 {}
N 300 -810 320 -810 {}
N 300 -1280 320 -1280 {}
N 320 -720 530 -720 {}
N 210 -930 260 -930 {}
N 70 -1000 300 -1000 {}
N 320 -810 320 -720 {}
N 530 -720 550 -720 {}
N 210 -810 260 -810 {}
N 70 -900 70 -840 {}
N 70 -780 70 -720 {}
N -20 -930 30 -930 {}
N -20 -810 30 -810 {}
N 70 -1040 70 -1000 {}
C {devices/opin.sym} 600 -1000 0 0 {name=p1 lab=X}
C {devices/ipin.sym} -20 -1070 0 0 {name=p2 lab=A0}
C {devices/ipin.sym} 210 -1070 0 0 {name=p3 lab=A1}
C {devices/ipin.sym} -220 -990 0 0 {name=p4 lab=S}
C {devices/lab_pin.sym} -320 -1280 0 0 {name=p5 sig_type=std_logic lab=VDD}
C {devices/lab_pin.sym} -330 -720 0 0 {name=p6 sig_type=std_logic lab=VSS}
C {sg13_lv_nmos.sym} -170 -810 0 0 {name=N0 w=550.00n l=130.00n ng=1 model=sg13_lv_nmos m=1}
C {sg13_lv_nmos.sym} 50 -930 0 0 {name=N1 w=740.00n l=130.00n ng=1 model=sg13_lv_nmos m=1}
C {sg13_lv_nmos.sym} 50 -810 0 0 {name=N2 w=740.00n l=130.00n ng=1 model=sg13_lv_nmos m=1}
C {sg13_lv_nmos.sym} 280 -930 0 0 {name=N3 w=740.00n l=130.00n ng=1 model=sg13_lv_nmos m=1}
C {sg13_lv_nmos.sym} 280 -810 0 0 {name=N4 w=740.00n l=130.00n ng=1 model=sg13_lv_nmos m=1}
C {sg13_lv_nmos.sym} 510 -840 0 0 {name=N5 w=2.96u l=130.00n ng=4 model=sg13_lv_nmos m=1}
C {sg13_lv_pmos.sym} -170 -1160 0 0 {name=P0 w=840.00n l=130.00n ng=1 model=sg13_lv_pmos m=1}
C {sg13_lv_pmos.sym} 50 -1190 0 0 {name=P1 w=1.000u l=130.00n ng=1 model=sg13_lv_pmos m=1}
C {sg13_lv_pmos.sym} 50 -1070 0 0 {name=P2 w=1.000u l=130.00n ng=1 model=sg13_lv_pmos m=1}
C {sg13_lv_pmos.sym} 280 -1190 0 0 {name=P3 w=1.000u l=130.00n ng=1 model=sg13_lv_pmos m=1}
C {sg13_lv_pmos.sym} 280 -1070 0 0 {name=P4 w=1.000u l=130.00n ng=1 model=sg13_lv_pmos m=1}
C {sg13_lv_pmos.sym} 510 -1150 0 0 {name=P5 w=4.48u l=130.00n ng=4 model=sg13_lv_pmos m=1}
C {devices/lab_wire.sym} 240 -1070 0 0 {name=l1 sig_type=std_logic lab=A1}
C {devices/lab_wire.sym} 0 -1070 0 0 {name=l2 sig_type=std_logic lab=A0}
C {devices/lab_wire.sym} -110 -990 0 0 {name=l3 sig_type=std_logic lab=Sb}
C {devices/lab_wire.sym} 0 -1190 0 0 {name=l4 sig_type=std_logic lab=S}
C {devices/lab_wire.sym} 240 -1190 0 0 {name=l6 sig_type=std_logic lab=Sb}
C {devices/lab_wire.sym} 240 -930 0 0 {name=l7 sig_type=std_logic lab=A1}
C {devices/lab_wire.sym} 240 -810 0 0 {name=l8 sig_type=std_logic lab=S}
C {devices/lab_wire.sym} 0 -930 0 0 {name=l9 sig_type=std_logic lab=A0}
C {devices/lab_wire.sym} 0 -810 0 0 {name=l10 sig_type=std_logic lab=Sb}
C {devices/title-3.sym} -1120 -40 0 0 {name=l_frame author="IHP PDK AUTHORS"}
C {devices/lab_wire.sym} 490 -1065 0 0 {name=l_style_net6 sig_type=std_logic lab=net6}
C {devices/lab_wire.sym} 70 -1130 0 0 {name=l_style_net4 sig_type=std_logic lab=net4}
C {devices/lab_wire.sym} 300 -1130 0 0 {name=l_style_net5 sig_type=std_logic lab=net5}
C {devices/lab_wire.sym} 300 -870 0 0 {name=l_style_net3 sig_type=std_logic lab=net3}
C {devices/lab_wire.sym} 70 -870 0 0 {name=l_style_net1 sig_type=std_logic lab=net1}
