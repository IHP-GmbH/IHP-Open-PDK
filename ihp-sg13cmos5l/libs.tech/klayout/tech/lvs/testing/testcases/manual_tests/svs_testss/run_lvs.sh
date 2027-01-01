#!/bin/bash
# ==============================================================
# Run manual SVS regression (1 PASS + 2 FAIL expected), check the run summary
# ==============================================================

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
RUN_LVS="${SCRIPT_DIR}/../../../../run_lvs.py"
MASTER_NETLIST="${SCRIPT_DIR}/svs_master_inv.cdl"
RUN_ROOT="$(mktemp -d "${TMPDIR:-/tmp}/sg13cmos5l_svs_testss_XXXXXX")"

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

# A layout netlist that cannot be read has to stop the run, also without a comparison
BAD_NETLIST="${RUN_ROOT}/bad.cdl"
printf '.subckt svs_inv a b\nM1 x\n.ends\n' > "${BAD_NETLIST}"
check_summary "12_bad_netlist" "Status .*FAIL" 1 --topcell=svs_inv \
  --netlist="${MASTER_NETLIST}" --layout_netlist="${BAD_NETLIST}"
check_summary "13_bad_netlist_net_only" "Status .*FAIL" 1 --topcell=svs_inv \
  --layout_netlist="${BAD_NETLIST}" --net_only

# Inductor markers that LVS has to stop at. The comparison alone would match in the
# first two layouts, and --net_only does not compare at all.
#   inductor          a marker with a name but without a coil beside good ones
#   inductor_touch    the same, but it touches the marker of a good coil
#   inductor_winding  the windings are drawn on the metal of the crossings
UNIT_DIR="${SCRIPT_DIR}/../../unit/ind_devices"
python3 - "${UNIT_DIR}/layout/inductor.gds" "${RUN_ROOT}" <<'EOF'
import sys
import klayout.db as kdb
WINDING, CROSSING = 126, 50  # GDS layers


def add_marker(top, x, y):
    top.shapes(top.layout().layer(27, 0)).insert(kdb.Box(x, y, x + 50000, y + 50000))
    top.shapes(top.layout().layer(63, 0)).insert(kdb.Text("inductor2", x + 25000, y + 25000))


def alone(top):
    add_marker(top, top.bbox().right + 100000, top.bbox().bottom)


def touch(top):
    markers = kdb.Region(top.begin_shapes_rec(top.layout().layer(27, 0))).merged()
    last = max(markers.each(), key=lambda marker: marker.bbox().right).bbox()
    add_marker(top, last.right, last.center().y)


def winding(top):
    top.flatten(True)
    shapes = top.shapes(top.layout().layer(WINDING, 0))
    top.shapes(top.layout().layer(CROSSING, 0)).insert(shapes)
    shapes.clear()


for name, change in ("", alone), ("_touch", touch), ("_winding", winding):
    layout = kdb.Layout()
    layout.read(sys.argv[1])
    change(layout.top_cell())
    layout.write(f"{sys.argv[2]}/inductor{name}.gds")
EOF
check_summary "7_good_inductors" "Status .*PASS" 0 \
  --layout="${UNIT_DIR}/layout/inductor.gds" --netlist="${UNIT_DIR}/netlist/inductor.cdl" \
  --ignore_top_ports_mismatch
for name in inductor inductor_touch inductor_winding; do
  check_summary "8_${name}" "Status .*FAIL" 1 \
    --layout="${RUN_ROOT}/${name}.gds" --netlist="${UNIT_DIR}/netlist/inductor.cdl" \
    --ignore_top_ports_mismatch
  check_summary "9_${name}_net_only" "Status .*FAIL" 1 \
    --layout="${RUN_ROOT}/${name}.gds" --net_only
done

# KLayout cannot write a result file, because a directory has its name
check_unwritten() {
  local case_name="$1"
  local blocked="${RUN_ROOT}/${case_name}/inductor$2"
  shift 2
  mkdir -p "${blocked}"
  check_summary "${case_name}" "did not write the result file" 1 \
    --layout="${UNIT_DIR}/layout/inductor.gds" --ignore_top_ports_mismatch \
    --run_dir="${RUN_ROOT}/${case_name}" "$@"
}
check_unwritten "14_netlist_not_written" "_extracted.cir" --netlist="${UNIT_DIR}/netlist/inductor.cdl"
check_unwritten "15_netlist_not_written_net_only" "_extracted.cir" --net_only
check_unwritten "16_database_not_written" ".lvsdb" --netlist="${UNIT_DIR}/netlist/inductor.cdl"

# A full disk can cut a result file off without a message, and KLayout still ends with
# exit status 0. This klayout does the same: it runs the real one and then cuts a file.
mkdir "${RUN_ROOT}/bin"
cat > "${RUN_ROOT}/bin/klayout" <<'EOF'
#!/bin/bash
"${REAL_KLAYOUT}" "$@"
status=$?
if compgen -G "${CUT_DIR}/*${CUT_FILE}" > /dev/null; then ${CUT} "${CUT_DIR}"/*"${CUT_FILE}"; fi
exit "${status}"
EOF
chmod +x "${RUN_ROOT}/bin/klayout"
REAL_KLAYOUT="$(command -v klayout)"
TWO_CELLS="${RUN_ROOT}/two_cells.cdl"
sed '/^\.SUBCKT BLACK_BOX/a MX1 A B B B sg13_lv_nmos w=1u l=130n' "${BLACK_BOX_NETLIST}" > "${TWO_CELLS}"

check_cut() {
  local case_name="$1"
  export REAL_KLAYOUT CUT_DIR="${RUN_ROOT}/${case_name}" CUT_FILE="$2" CUT="$3"
  shift 3
  PATH="${RUN_ROOT}/bin:${PATH}" check_summary "${case_name}" "did not write the result file .*${CUT_FILE}" 1 \
    --layout_netlist="${TWO_CELLS}" --run_dir="${CUT_DIR}" "$@"
}
check_cut "17_cut_in_header" "_extracted.cir" "truncate -s 50" --net_only
check_cut "17_cut_between_cells" "_extracted.cir" "sed -i /^.ENDS/q" --net_only
check_cut "17_cut_in_cell" "_extracted.cir" "sed -i \$d" --net_only
check_cut "17_cut_before_comparison" ".lvsdb" "sed -i /^Z(/,\$d" --netlist="${TWO_CELLS}"

# The check has to find each place at which a file can be cut off
check_summary "18_two_cells" "LVS_CIRCUITS: 2" 0 --run_dir="${RUN_ROOT}/18_cut_off" \
  --netlist="${TWO_CELLS}" --layout_netlist="${TWO_CELLS}"
echo "Running 18_cut_off"
if python3 - "${RUN_LVS}" "${RUN_ROOT}/18_cut_off" <<'EOF'
import glob
import os
import sys
sys.path.insert(0, os.path.dirname(sys.argv[1]))
from run_lvs import is_complete_database, is_complete_netlist

netlist, = glob.glob(sys.argv[2] + "/*_extracted.cir")
database, = glob.glob(sys.argv[2] + "/*.lvsdb")
part = sys.argv[2] + "/part"
for path, check in (netlist, lambda name: is_complete_netlist(name, 2)), (database, is_complete_database):
    data = open(path, "rb").read()
    passed = []
    for size in range(len(data) + 1):
        with open(part, "wb") as cut:
            cut.write(data[:size])
        if check(part):
            passed.append(size)
    print(f"     {os.path.basename(path)}: {len(data)} places")
    if passed != [len(data)]:
        sys.exit(f"     complete with {passed} of {len(data)} bytes")
# A netlist without cells has only its header
with open(part, "w") as empty:
    empty.write("* Extracted by KLayout\n")
if not is_complete_netlist(part, 0) or is_complete_netlist(part, 1):
    sys.exit("     a netlist without cells is not judged right")
EOF
then
  echo "  -> 18_cut_off: PASSED"
else
  echo "  -> 18_cut_off: FAILED"
  FAILED=$((FAILED + 1))
fi

# Two runs at the same time in one directory, each has to report its own result. Their
# result files have different names, inductor.* and __layout_netlist_dummy__.*
check_summary "10_parallel_match" "Status .*PASS" 0 \
  --layout="${UNIT_DIR}/layout/inductor.gds" --netlist="${UNIT_DIR}/netlist/inductor.cdl" \
  --ignore_top_ports_mismatch > "${RUN_ROOT}/10_result.txt" &
check_summary "11_parallel_mismatch" "Status .*FAIL" 0 --topcell=svs_inv \
  --netlist="${MASTER_NETLIST}" --layout_netlist="${SCRIPT_DIR}/svs_layout_conn_fail.cdl"
wait
cat "${RUN_ROOT}/10_result.txt"
grep -q "PASSED" "${RUN_ROOT}/10_result.txt" || FAILED=$((FAILED + 1))
# Scripts find the result files of --layout_netlist without --layout by these names
for file in .lvsdb _extracted.cir; do
  if [[ ! -f "${RUN_ROOT}/1_pass_match/__layout_netlist_dummy__${file}" ]]; then
    echo "  -> __layout_netlist_dummy__${file} is missing"
    FAILED=$((FAILED + 1))
  fi
done

if [[ "${FAILED}" -ne 0 ]]; then
  echo "SVS regression FAILED (${FAILED} case(s) mismatched expected outcome)."
  echo "Logs: ${RUN_ROOT}"
  exit 1
fi

echo "SVS regression PASSED (1 PASS + 2 FAIL as expected, 23 more checks)."
echo "Logs: ${RUN_ROOT}"
