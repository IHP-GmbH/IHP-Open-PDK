#!/bin/bash
# ==============================================================
# LVS checks for open and shorted turns of an inductor
# ==============================================================
# LVS stops with an error:
#   open       the vias at one end of one crossing are missing
#   short      a bar on the winding metal shorts two turns
#   cross      a bar on the metal of the crossings shorts two turns
#   wrong      the winding is drawn on the metal of the crossings
#   wire       a wire on the winding metal meets a port on the metal of the crossings
#   over_open  the lead LA is cut, and the winding metal passes over the port LA
#   tap_open   the lead LC is cut, and the metal of the crossings passes over the port LC
#   under_open the lead LA is cut, and the winding metal ends within the port LA
#   flare_open the same, and the lead is wider than the port at the marker edge
#   parallel   a second strip, with its own vias, runs beside a crossing
# The same without the cut matches:
#   over, under, flare
# So do the single-ended coils, both ports have to be drawn:
#   single     the port LB is not connected to anything
#   ground     the port LB is tied to a substrate tap
# LVS only warns. The same shapes can be legal, as the first three are:
#   reinforce  a bar below the coil runs along one lead
#   ring       a ring below the coil is connected once to one lead
#   pad        a pad on the winding metal lies inside the turns
#   strap      a bar on the first metal below the coil shorts two turns
#   bypass     open, and a bar below the coil joins the two arcs elsewhere
#   outside    two turns are led out of the marker and joined there
#   wires      a wire on the winding metal meets a port beside the one of its lead
#   edge       a ring on the winding metal runs along the marker edge over the ports. It
#              changes the measured sizes, so this case is not compared
#   double     open, and a bar on the metal of the crossings joins both leads
# With --allow_inductor_loop a closed loop (short, cross, parallel) is only a warning.
#
# The layouts are made by create_ind_checks_testcases.py in the
# testing directory of ihp-sg13g2.
# ==============================================================

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
RUN_LVS="${SCRIPT_DIR}/../../../../run_lvs.py"
RUN_ROOT="$(mktemp -d "${TMPDIR:-/tmp}/sg13cmos5l_ind_checks_XXXXXX")"

FAILED=0

run_case() {
  local layout="$1" topcell="$2" mode="$3" expected="$4"
  shift 4
  local case_dir="${RUN_ROOT}/${layout}_${mode}$*"
  local case_log="${case_dir}/output.txt"
  local actual="UNKNOWN"
  local status=0
  local result="MATCH"

  mkdir -p "${case_dir}"
  python3 "${RUN_LVS}" \
    --layout="${SCRIPT_DIR}/${layout}.gds" \
    --topcell="${topcell}" \
    --netlist="${SCRIPT_DIR}/coils.cdl" \
    --run_mode="${mode}" \
    --run_dir="${case_dir}" \
    --ignore_top_ports_mismatch "$@" > "${case_log}" 2>&1 || status=$?

  [[ "$*" != *--net_only* ]] || result="NET_ONLY"
  if grep -qE "Congratulations! Netlists match|LVS extracted netlist at" "${case_log}" \
    && [[ "${status}" -eq 0 ]] && ! grep -q "Netlists don't match" "${case_log}"; then
    actual="${result}"
    if grep -q "WARNING : inductor.*closed loop.*Allowed by --allow_inductor_loop" "${case_log}"; then
      actual="${result}, LOOP_ALLOWED"
    elif grep -q "WARNING : inductor.*only through a metal below the coil" "${case_log}"; then
      actual="${result}, BYPASS"
    elif grep -q "WARNING : inductor.*a metal below the coil closes a loop" "${case_log}"; then
      actual="${result}, LOOP_BELOW"
    elif grep -q "WARNING : inductor.*metal of the winding is not connected" "${case_log}"; then
      actual="${result}, LOOSE_METAL"
    elif grep -q "WARNING : inductor.*metal that leaves the marker beside the ports" "${case_log}"; then
      actual="${result}, LEAVES_MARKER"
    elif grep -q "WARNING : inductor.*metal from outside meets a port, but not its lead" "${case_log}"; then
      actual="${result}, SECOND_METAL"
    elif grep -q "WARNING : inductor.*metal of the coil ends without a port" "${case_log}"; then
      actual="${result}, DEAD_END"
    fi
  elif grep -q "the winding is not connected from port to port" "${case_log}"; then
    actual="OPEN"
  elif grep -q "the winding has a closed loop" "${case_log}"; then
    actual="SHORT"
  elif grep -q "there is no metal of the winding" "${case_log}"; then
    actual="NO_WINDING"
  fi
  # An error has to stop the run
  if [[ "${actual}" != "${result}"* && "${status}" -eq 0 ]]; then
    actual="${actual}, exit status 0"
  fi

  if [[ "${actual}" == "${expected}" ]]; then
    echo "  -> ${layout}, ${mode}${*:+ $*}: PASSED (${actual})"
  else
    echo "  -> ${layout}, ${mode}${*:+ $*}: FAILED (actual=${actual}, expected=${expected})"
    FAILED=$((FAILED + 1))
  fi
}

for mode in flat deep; do
  for coil in ind2 ind3; do
    run_case "${coil}" "${coil}" "${mode}" "MATCH"
    run_case "${coil}_open" "${coil}" "${mode}" "OPEN"
    run_case "${coil}_short" "${coil}" "${mode}" "SHORT"
    run_case "${coil}_cross" "${coil}" "${mode}" "SHORT"
    run_case "${coil}_strap" "${coil}" "${mode}" "MATCH, LOOP_BELOW"
  done
  run_case "ind2_wrong" "ind2" "${mode}" "NO_WINDING"
  # A lead that is not connected
  run_case "ind3_over" "ind3" "${mode}" "MATCH"
  run_case "ind2_wire" "ind2" "${mode}" "OPEN"
  for layout in ind3_over_open ind3_tap_open; do
    run_case "${layout}" "ind3" "${mode}" "OPEN"
    run_case "${layout}" "ind3" "${mode}" "OPEN" --net_only
  done
  run_case "ind2_under" "ind2" "${mode}" "MATCH"
  run_case "ind2_flare" "ind2" "${mode}" "MATCH"
  run_case "ind2_under_open" "ind2" "${mode}" "OPEN"
  run_case "ind2_flare_open" "ind2" "${mode}" "OPEN"
  run_case "ind2_flare_open" "ind2" "${mode}" "OPEN" --net_only
  # The option turns a closed loop into a warning and nothing else
  run_case "ind2_parallel" "ind2" "${mode}" "SHORT"
  run_case "ind2_parallel" "ind2" "${mode}" "MATCH, LOOP_ALLOWED" --allow_inductor_loop
  run_case "ind2" "ind2" "${mode}" "MATCH" --allow_inductor_loop
  run_case "ind2_open" "ind2" "${mode}" "OPEN" --allow_inductor_loop
  run_case "ind2_wrong" "ind2" "${mode}" "NO_WINDING" --allow_inductor_loop
  run_case "ind2_strap" "ind2" "${mode}" "MATCH, LOOP_BELOW" --allow_inductor_loop
  run_case "ind3_cross" "ind3" "${mode}" "MATCH, LOOP_ALLOWED" --allow_inductor_loop
  # Single-turn and single-ended coils
  run_case "ind1" "ind1" "${mode}" "MATCH"
  run_case "ind2_single" "ind2_single" "${mode}" "MATCH"
  run_case "ind1_ground" "ind1_ground" "${mode}" "MATCH"
  # Legal metal, these must not stop the run
  run_case "ind2_edge" "ind2" "${mode}" "NET_ONLY, LOOSE_METAL" --net_only
  run_case "ind2_reinforce" "ind2" "${mode}" "MATCH, LOOP_BELOW"
  run_case "ind2_ring" "ind2" "${mode}" "MATCH, LOOP_BELOW"
  run_case "ind2_pad" "ind2" "${mode}" "MATCH, LOOSE_METAL"
  # Limits of the check, a warning only
  run_case "ind2_wires" "ind2" "${mode}" "MATCH, SECOND_METAL"
  run_case "ind2_bypass" "ind2" "${mode}" "MATCH, BYPASS"
  run_case "ind2_outside" "ind2" "${mode}" "MATCH, LEAVES_MARKER"
  run_case "ind2_double" "ind2" "${mode}" "MATCH, DEAD_END"
done

echo "Logs: ${RUN_ROOT}"
if [[ "${FAILED}" -ne 0 ]]; then
  echo "Inductor checks FAILED (${FAILED} case(s))."
  exit 1
fi
echo "Inductor checks PASSED (80 cases)."
