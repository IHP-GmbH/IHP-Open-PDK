########################################################################
#
# Copyright 2026 IHP PDK Authors
#
# Licensed under the Apache License, Version 2.0 (the "License");
# you may not use this file except in compliance with the License.
# You may obtain a copy of the License at
#
#    https://www.apache.org/licenses/LICENSE-2.0
#
# Unless required by applicable law or agreed to in writing, software
# distributed under the License is distributed on an "AS IS" BASIS,
# WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
# See the License for the specific language governing permissions and
# limitations under the License.
#
########################################################################
#
# Tcl script:  Setup for reading the IO cells into magic
#
# Source this before "gds read" of a layout with cells of sg13cmos5l_io.gds.
# With LibreLane, give the same patterns in MAGIC_GDS_FLATGLOB of the
# design configuration.
#
# NOTES:
# 1. These subcells hold the tap contacts of guard rings whose diffusion
#    and Metal1 the pad cell draws as well.  Magic reports this as "This
#    layer can't abut or partially overlap between subcells" and "Can't
#    overlap those layers".  The other subcells need no flattening.
# 2. Errors inside a flattened subcell are still reported in the pad
#    cell.  Do not source this to check one of these subcells as the top
#    cell: magic would flatten it away and check an empty cell.

gds flatglob sg13cmos5l_DCPDiode
gds flatglob sg13cmos5l_Clamp_P2N2D
gds flatglob sg13cmos5l_Clamp_P15N15D
gds flatglob sg13cmos5l_LevelDown
gds flatglob sg13cmos5l_LevelUp
gds flatglob sg13cmos5l_LevelUpInv
gds flatglob sg13cmos5l_RCClampInverter
