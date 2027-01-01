#!/bin/bash
# ==============================================================
# Run manual SVS regression (1 PASS + 2 FAIL expected), check the run summary
# ==============================================================

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
RUN_LVS="${SCRIPT_DIR}/../../../../run_lvs.py"
MASTER_NETLIST="${SCRIPT_DIR}/svs_master_inv.cdl"
RUN_ROOT="${TMPDIR:-/tmp}/sg13cmos5l_svs_testss_$(date +%Y_%m_%d_%H_%M_%S)"

FAILED=0

run_case() {
  local case_name="$1"
  local layout_netlist="$2"
  local expected="$3"
  local case_dir="${RUN_ROOT}/${case_name}"
  local case_log="${case_dir}/${case_name}.log"
  local status=0
  local expected_status=0

  # --fail_on_mismatch has to turn a mismatch into exit status 1
  [[ "${expected}" == "PASS" ]] || expected_status=1

  mkdir -p "${case_dir}"

  echo "Running ${case_name} (expected: ${expected})"
  python3 "${RUN_LVS}" \
    --topcell=svs_inv \
    --netlist="${MASTER_NETLIST}" \
    --layout_netlist="${layout_netlist}" \
    --run_mode=deep \
    --run_dir="${case_dir}" \
    --fail_on_mismatch > "${case_log}" 2>&1 || status=$?

  local actual="UNKNOWN"
  if grep -q "Congratulations! Netlists match." "${case_log}"; then
    actual="PASS"
  elif grep -q "ERROR : Netlists don't match" "${case_log}"; then
    actual="FAIL"
  fi

  if [[ "${actual}" == "${expected}" && "${status}" -eq "${expected_status}" ]]; then
    echo "  -> ${case_name}: PASSED (actual=${actual}, exit status ${status})"
  else
    echo "  -> ${case_name}: FAILED (actual=${actual}, expected=${expected}, exit status ${status})"
    FAILED=$((FAILED + 1))
  fi
}

run_case "1_pass_match" "${SCRIPT_DIR}/svs_layout_match.cdl" "PASS"
run_case "2_fail_connection" "${SCRIPT_DIR}/svs_layout_conn_fail.cdl" "FAIL"
run_case "3_fail_parameter" "${SCRIPT_DIR}/svs_layout_param_fail.cdl" "FAIL"

# Runs in the directory of 1_pass_match, without --fail_on_mismatch. A run that
# cannot start must not show the PASS of the earlier run.
check_summary() {
  local case_name="$1"
  local expected_text="$2"
  local expected_status="$3"
  local status=0
  shift 3

  echo "Running ${case_name}"
  python3 "${RUN_LVS}" --run_mode=deep --run_dir="${RUN_ROOT}/1_pass_match" "$@" \
    > "${RUN_ROOT}/${case_name}.log" 2>&1 || status=$?

  if [[ "${status}" -eq "${expected_status}" ]] \
    && grep -q "${expected_text}" "${RUN_ROOT}/${case_name}.log"; then
    echo "  -> ${case_name}: PASSED (exit status ${status})"
  else
    echo "  -> ${case_name}: FAILED (exit status ${status}, expected: ${expected_text})"
    FAILED=$((FAILED + 1))
  fi
}

MATCH_NETLIST="${SCRIPT_DIR}/svs_layout_match.cdl"
BLACK_BOX_NETLIST="${SCRIPT_DIR}/svs_black_box.cdl"

check_summary "4_missing_netlist" "Status .*FAIL" 1 --topcell=svs_inv \
  --netlist="${RUN_ROOT}/missing.cdl" --layout_netlist="${MATCH_NETLIST}"
check_summary "5_missing_netlist_net_only" "Status .*FAIL" 1 --topcell=svs_inv \
  --layout_netlist="${RUN_ROOT}/missing.cdl" --net_only
# No --topcell: the cell without devices has to be named all the same
check_summary "6_black_box_warning" "not compared.*: BLACK_BOX" 0 \
  --netlist="${BLACK_BOX_NETLIST}" --layout_netlist="${BLACK_BOX_NETLIST}"

if [[ "${FAILED}" -ne 0 ]]; then
  echo "SVS regression FAILED (${FAILED} case(s) mismatched expected outcome)."
  echo "Logs: ${RUN_ROOT}"
  exit 1
fi

echo "SVS regression PASSED (1 PASS + 2 FAIL as expected, 3 run summaries)."
echo "Logs: ${RUN_ROOT}"
