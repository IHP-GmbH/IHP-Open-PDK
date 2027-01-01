#!/bin/bash
#==========================================================================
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
# SPDX-License-Identifier: Apache-2.0
#==========================================================================

# Usage: run_lvs.sh <PDK directory>
# Strict LVS (without --ignore_top_ports_mismatch) of an NMOS with a substrate tie, against
# netlists that declare the substrate with ".GLOBAL sub!" as the xschem symbol sub.sym does.

LVS_DIR="$1/libs.tech/klayout/tech/lvs"
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
RUN_DIR="$(mktemp -d)"
trap 'rm -rf "${RUN_DIR}"' EXIT
FAILED=0

check() { # <expected: PASS|FAIL> <name of the variant> <sed expression> [layout]
  sed -E "$3" "${SCRIPT_DIR}/nmos_global_sub.cdl" > "${RUN_DIR}/$2.cdl"
  for mode in flat deep; do
    result=ERROR
    python3 "${LVS_DIR}/run_lvs.py" --layout="${SCRIPT_DIR}/${4:-nmos_global_sub}.gds" \
      --netlist="${RUN_DIR}/$2.cdl" --run_mode="${mode}" --run_dir="${RUN_DIR}/$2_${mode}" \
      > "${RUN_DIR}/$2_${mode}.log" 2>&1
    grep -q "Congratulations! Netlists match" "${RUN_DIR}/$2_${mode}.log" && result=PASS
    grep -q "Netlists don't match" "${RUN_DIR}/$2_${mode}.log" && result=FAIL
    echo "$2 (${mode}): expected $1, got ${result}"
    [ "${result}" = "$1" ] || { FAILED=1; tail -n 20 "${RUN_DIR}/$2_${mode}.log"; }
  done
}

check PASS global_sub ""
check PASS no_global "/^\.GLOBAL/d"
check FAIL gate_renamed "s/\<g\>/gate/"
check FAIL bulk_on_source "s/^(MM1 d g s) sub!/\1 s/"
check FAIL sub_on_gate "s/sub! (sg13|ptap1)/bulk \1/; s/^(MM1 d) g/\1 sub!/; s/^(\.subckt .*) g /\1 /"
check FAIL sub_on_tie "s/sub! (sg13|ptap1)/bulk \1/; s/^RRT1 vss/RRT1 sub!/; s/^(\.subckt .*) vss/\1/"

# Layouts with the label sub! on the wrong net. The port of this net is missing in the netlist.
check FAIL label_on_gate "s/^(MM1 d) g/\1 inner/; s/^(\.subckt .*) g /\1 /" nmos_label_on_gate
check FAIL label_on_tie "s/^RRT1 vss/RRT1 inner/; s/^(\.subckt .*) vss/\1/" nmos_label_on_tie

# Layout with separate substrate nets below the NMOS and the tie. It is not known which is sub!.
check FAIL split_sub_on_nmos "s/^RRT1 vss sub!/RRT1 vss inner/" nmos_split_substrate
check FAIL split_sub_on_tie "s/^(MM1 d g s) sub!/\1 inner/" nmos_split_substrate

exit "${FAILED}"
