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
N 470 -620 470 -700 {}
N 100 -270 180 -270 {}
N 100 -180 100 -240 {}
N 350 -820 470 -820 {}
N 280 -620 280 -700 {}
N 100 -760 100 -820 {}
N 280 -730 350 -730 {}
N 100 -730 170 -730 {}
N 180 -270 180 -390 {}
N 180 -390 180 -520 {}
N 100 -520 180 -520 {}
N 100 -420 100 -490 {}
N 30 -270 60 -270 {}
N 280 -620 470 -620 {}
N 100 -550 100 -620 {}
N 100 -300 100 -360 {}
N 100 -620 100 -700 {}
N 470 -620 520 -620 {}
N 180 -180 180 -270 {}
N -46 -820 100 -820 {}
N 220 -730 240 -730 {}
N 470 -760 470 -820 {}
N 60 -520 60 -730 {}
N 410 -730 430 -730 {}
N 20 -730 60 -730 {}
N 100 -820 170 -820 {}
N 30 -390 60 -390 {}
N 470 -820 540 -820 {}
N 470 -730 540 -730 {}
N 540 -730 540 -820 {}
N 100 -620 280 -620 {}
N 350 -730 350 -820 {}
N 280 -820 350 -820 {}
N 100 -180 180 -180 {}
N 170 -730 170 -820 {}
N -50 -180 100 -180 {}
N 100 -390 180 -390 {}
N 170 -820 280 -820 {}
N 280 -760 280 -820 {}
C {devices/opin.sym} 520 -620 0 0 {name=p1 lab=Y}
C {devices/ipin.sym} 20 -730 0 0 {name=p2 lab=A}
C {devices/ipin.sym} 30 -390 0 0 {name=p3 lab=B}
C {devices/ipin.sym} 30 -270 0 0 {name=p4 lab=C}
C {devices/lab_pin.sym} -46 -820 0 0 {name=p5 sig_type=std_logic lab=VDD}
C {devices/lab_pin.sym} -50 -180 0 0 {name=p6 sig_type=std_logic lab=VSS}
C {sg13_lv_nmos.sym} 80 -520 0 0 {name=N0 w=1.48u l=130.00n ng=2 model=sg13_lv_nmos m=1}
C {sg13_lv_nmos.sym} 80 -390 0 0 {name=N1 w=1.48u l=130.00n ng=2 model=sg13_lv_nmos m=1}
C {sg13_lv_nmos.sym} 80 -270 0 0 {name=N2 w=1.48u l=130.00n ng=2 model=sg13_lv_nmos m=1}
C {sg13_lv_pmos.sym} 80 -730 0 0 {name=P0 w=2.24u l=130.00n ng=2 model=sg13_lv_pmos m=1}
C {sg13_lv_pmos.sym} 260 -730 0 0 {name=P1 w=2.24u l=130.00n ng=2 model=sg13_lv_pmos m=1}
C {sg13_lv_pmos.sym} 450 -730 0 0 {name=P2 w=2.24u l=130.00n ng=2 model=sg13_lv_pmos m=1}
C {devices/lab_wire.sym} 40 -270 0 0 {name=l1 sig_type=std_logic lab=C}
C {devices/lab_wire.sym} 230 -730 0 0 {name=l2 sig_type=std_logic lab=B}
C {devices/lab_wire.sym} 420 -730 0 0 {name=l3 sig_type=std_logic lab=C}
C {devices/lab_wire.sym} 40 -390 0 0 {name=l4 sig_type=std_logic lab=B}
C {devices/title-3.sym} -1000 460 0 0 {name=l_frame author="IHP PDK AUTHORS"}
C {devices/lab_wire.sym} 100 -455 0 0 {name=l_style_net2 sig_type=std_logic lab=net2}
C {devices/lab_wire.sym} 100 -330 0 0 {name=l_style_net3 sig_type=std_logic lab=net3}
