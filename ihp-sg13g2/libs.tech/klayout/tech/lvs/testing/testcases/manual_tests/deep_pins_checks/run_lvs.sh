#!/bin/bash
# ==============================================================
# Deep mode checks for the removal of dangling subcircuit pins.
#
# A cell of subcells that lost all its pins would have no net left, and simplify
# or purge would delete it before the comparison. LVS then matched a wrong number
# of such cells, or stopped with a RuntimeError in strict port mode. The unit
# regression can only hold cases that match and ignores the top-level ports, so
# these cases live here. Each one declares the verdict it expects, and ERROR means
# that LVS stopped without a verdict.
# ==============================================================

set -uo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
RUN_LVS="${SCRIPT_DIR}/../../../../run_lvs.py"
LAYOUT="${SCRIPT_DIR}/../../unit/mos_devices/layout/sg13_lv_nmos_dummy_hier.gds"
MATCHING="${SCRIPT_DIR}/../../unit/mos_devices/netlist/sg13_lv_nmos_dummy_hier.cdl"
GROUP_MISSING="${SCRIPT_DIR}/nmos_group_missing.cdl"
RUN_ROOT="${TMPDIR:-/tmp}/sg13g2_deep_pins_checks_$(date +%Y_%m_%d_%H_%M_%S)"

FAILED=0

# run_case <name> <netlist> <expected verdict> [run_lvs.py options]
run_case() {
  local case_name="$1" netlist="$2" expected="$3"
  shift 3
  local case_dir="${RUN_ROOT}/${case_name}"
  local case_log="${case_dir}/${case_name}.log"

  mkdir -p "${case_dir}"

  echo "Running ${case_name} (expected: ${expected})"
  python3 "${RUN_LVS}" --layout="${LAYOUT}" --netlist="${netlist}" \
    --run_dir="${case_dir}" --run_mode=deep "$@" > "${case_log}" 2>&1 || true

  local actual="ERROR"
  if grep -q "Congratulations! Netlists match" "${case_log}"; then
    actual="PASS"
  elif grep -q "ERROR : Netlists don't match" "${case_log}"; then
    actual="FAIL"
  fi

  if [[ "${actual}" == "${expected}" ]]; then
    echo "  -> ${case_name}: OK (actual=${actual})"
  else
    echo "  -> ${case_name}: UNEXPECTED (actual=${actual}, expected=${expected})"
    FAILED=$((FAILED + 1))
  fi
}

# Floating NMOS dummies in cells of subcells, as many in the schematic as in the layout.
run_case "1_match" "${MATCHING}" "PASS"

# One cell more in the schematic.
run_case "2_group_missing" "${GROUP_MISSING}" "FAIL" --ignore_top_ports_mismatch
run_case "3_group_missing_strict_ports" "${GROUP_MISSING}" "FAIL"
run_case "4_group_missing_purge_only" "${GROUP_MISSING}" "FAIL" \
  --ignore_top_ports_mismatch --no_simplify --purge

if [[ "${FAILED}" -ne 0 ]]; then
  echo "Deep mode pin checks FAILED (${FAILED} case(s) did not behave as recorded)."
  echo "Logs: ${RUN_ROOT}"
  exit 1
fi

echo "Deep mode pin checks PASSED."
echo "Logs: ${RUN_ROOT}"
