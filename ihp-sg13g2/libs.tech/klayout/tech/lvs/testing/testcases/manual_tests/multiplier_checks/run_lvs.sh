#!/bin/bash
# ==============================================================
# LVS checks for the multiplier m.
#
# Each case declares the verdict it expects and the script fails if a case does
# not give it. The unit regression can only hold cases that match, so the
# netlists with a wrong m are tested here.
# ==============================================================

set -uo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
RUN_LVS="${SCRIPT_DIR}/../../../../run_lvs.py"
RUN_ROOT="${TMPDIR:-/tmp}/sg13g2_multiplier_checks_$(date +%Y_%m_%d_%H_%M_%S)"

FAILED=0

run_case() {
  local case_name="$1"
  local layout="$2"
  local topcell="$3"
  local netlist="$4"
  local expected="$5"
  local case_dir="${RUN_ROOT}/${case_name}"
  local case_log="${case_dir}/${case_name}.log"

  mkdir -p "${case_dir}"

  echo "Running ${case_name} (expected: ${expected})"
  python3 "${RUN_LVS}" \
    --layout="${SCRIPT_DIR}/${layout}" \
    --topcell="${topcell}" \
    --netlist="${SCRIPT_DIR}/${netlist}" \
    --run_dir="${case_dir}" \
    --ignore_top_ports_mismatch > "${case_log}" 2>&1 || true

  local actual="UNKNOWN"
  if grep -q "Congratulations! Netlists match" "${case_log}"; then
    actual="PASS"
  elif grep -q "ERROR : Netlists don't match" "${case_log}"; then
    actual="FAIL"
  elif grep -q "is not supported, .* must be" "${case_log}"; then
    actual="ERROR"
  fi

  if [[ "${actual}" == "${expected}" ]]; then
    echo "  -> ${case_name}: OK (actual=${actual})"
  else
    echo "  -> ${case_name}: UNEXPECTED (actual=${actual}, expected=${expected})"
    FAILED=$((FAILED + 1))
  fi
}

run_case "moscap_single_match" \
  "multiplier_cases.gds" "moscap_single" "moscap_single_match.cdl" "PASS"
run_case "moscap_single_wrong_m" \
  "multiplier_cases.gds" "moscap_single" "moscap_single_wrong_m.cdl" "FAIL"
run_case "svaricap_pair_match" \
  "multiplier_cases.gds" "svaricap_pair" "svaricap_pair_match.cdl" "PASS"
run_case "svaricap_pair_wrong_m" \
  "multiplier_cases.gds" "svaricap_pair" "svaricap_pair_wrong_m.cdl" "FAIL"
run_case "inductor_single_match" \
  "multiplier_cases.gds" "inductor_single" "inductor_single_match.cdl" "PASS"
run_case "inductor_single_wrong_m" \
  "multiplier_cases.gds" "inductor_single" "inductor_single_wrong_m.cdl" "FAIL"
run_case "isolbox_single_match" \
  "multiplier_cases.gds" "isolbox_single" "isolbox_single_match.cdl" "PASS"
run_case "isolbox_single_wrong_m" \
  "multiplier_cases.gds" "isolbox_single" "isolbox_single_wrong_m.cdl" "FAIL"
run_case "svaricap_pair_no_m" \
  "multiplier_cases.gds" "svaricap_pair" "svaricap_pair_no_m.cdl" "FAIL"
run_case "svaricap_pair_zero_m" \
  "multiplier_cases.gds" "svaricap_pair" "svaricap_pair_zero_m.cdl" "ERROR"
run_case "svaricap_pair_negative_m" \
  "multiplier_cases.gds" "svaricap_pair" "svaricap_pair_negative_m.cdl" "ERROR"
run_case "svaricap_pair_ny" \
  "multiplier_cases.gds" "svaricap_pair" "svaricap_pair_ny.cdl" "ERROR"

if [[ "${FAILED}" -ne 0 ]]; then
  echo "multiplier checks FAILED (${FAILED} case(s) did not behave as recorded)."
  echo "Logs: ${RUN_ROOT}"
  exit 1
fi

echo "multiplier checks PASSED (12 cases behaved as recorded)."
echo "Logs: ${RUN_ROOT}"
