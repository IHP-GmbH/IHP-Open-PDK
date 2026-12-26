#==========================================================================
# Copyright 2024 IHP PDK Authors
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
# SPDX-License-Identifier: Apache-2.0
#==========================================================================

#=========================================================================
# ---------------------------------- LVS ---------------------------------
#=========================================================================

SHELL        := /bin/bash

.DEFAULT_GOAL := all

all: test-LVS

test-LVS: test-LVS-switch  test-LVS-main

#=================================
# ----- test-LVS_regression ------
#=================================

.ONESHELL:
test-LVS-main:
	@echo "========== LVS-$* testing =========="
	@ python3 run_regression.py

.ONESHELL:
test-LVS-%:
	@echo "========== LVS-$* testing =========="
	@ python3 run_regression.py --device=$*

#================================
# ------ test-LVS-stdcells ------
#================================

.ONESHELL:
test-LVS-cells:
	@echo "========== SG13G2-Cells Testing =========="
	@ python3 create_cell_testcases.py
	@ python3 run_regression_cells.py

.ONESHELL:
test-LVS-SVS:
	@echo "========== SG13G2 Manual SVS Regression =========="
	@bash testcases/manual_tests/svs_testss/run_lvs.sh

#===================================
# ----- test-LVS-res-tap-checks ----
#===================================

# Explicit target, see test-LVS-cmomi-checks below.
.ONESHELL:
test-LVS-res-tap-checks:
	@echo "========== SG13G2 Series Resistor Tap LVS Checks =========="
	@bash testcases/manual_tests/series_res_tap_checks/run_lvs.sh

#=================================
# ----- test-LVS-cmomi-checks ----
#=================================

# Explicit target, so it does not fall through to the test-LVS-% pattern rule
# above and get handed to run_regression.py as a device group.
.ONESHELL:
test-LVS-cmomi-checks:
	@echo "========== SG13G2 cap_cmomi LVS Checks =========="
	@bash testcases/manual_tests/cap_cmomi_checks/run_lvs.sh

#=================================
# ----- test-LVS-cmomf-checks ----
#=================================

# Same reasoning as the cmomi target above: explicit, so it does not fall
# through to the test-LVS-% pattern rule.
.ONESHELL:
test-LVS-cmomf-checks:
	@echo "========== SG13G2 cap_cmomf LVS Checks =========="
	@bash testcases/manual_tests/cap_cmomf_checks/run_lvs.sh

#=================================
# -------- test-LVS-switch -------
#=================================

.ONESHELL:
test-LVS-switch:
	@echo "========== LVS-Switch Testing =========="
	@python3 ../run_lvs.py --layout=testcases/extraction_checking/sg13_lv_nmos.gds --netlist=testcases/extraction_checking/sg13_lv_nmos.cdl --run_mode=deep --run_dir=test_nmos_deep
	@python3 ../run_lvs.py --layout=testcases/extraction_checking/sg13_lv_nmos.gds --netlist=testcases/extraction_checking/sg13_lv_nmos.cdl --run_mode=flat --run_dir=test_nmos_flat

#==============================
# -------- LIST DEVICES -------
#==============================

.ONESHELL:
list-devices:
	@echo "test-LVS-MOS"
	@echo "test-LVS-RFMOS"
	@echo "test-LVS-BJT"
	@echo "test-LVS-DIODE"
	@echo "test-LVS-RES"
	@echo "test-LVS-CAP"
	@echo "test-LVS-ESD"
	@echo "test-LVS-IND"
	@echo "test-LVS-TAP"

#==========================
# --------- HELP ----------
#==========================

# Help Target
help:
	@echo "\n ==== The following are some of the valid targets for this Makefile ====\n"
	@echo "... all                        (the default if no target is provided             )"
	@echo "... test-LVS                   (To run LVS for all devices with switching test   )"
	@echo "... test-LVS-main              (To run LVS for all devices                       )"
	@echo "... test-LVS-stdcells          (To run LVS for all standard cells                )"
	@echo "... test-LVS-SVS               (To run manual SVS regression: 1 PASS + 2 FAIL     )"
	@echo "... test-LVS-res-tap-checks    (To run the series resistor tap checks            )"
	@echo "... test-LVS-cmomi-checks      (To run the cap_cmomi detection-limit checks      )"
	@echo "... test-LVS-cmomf-checks      (To run the cap_cmomf detection-limit checks      )"
	@echo "... test-LVS-switch            (To run simple LVS switching test                 )"
	@echo "... test-LVS-<device>          (To run LVS for specific device group             )"
	@echo "... list-devices               (To list all available device groups              )"
