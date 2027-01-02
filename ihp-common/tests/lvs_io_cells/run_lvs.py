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

"""Strict LVS of the IO cells of a PDK against the CDL of the library.

Usage: run_lvs.py <PDK directory>

Every pad, corner and filler cell and a row of all of them must match the CDL
in deep mode, with the sizes of the taps (see tap_size.py). Changed netlists
(one wrong net, device or size) and a row with a gap in the rails must fail.

A single pad has its supply rails in several pieces that only the pad ring
joins, so the rails of a single cell are implicit nets. That would hide an
open rail, so the row runs without implicit nets.
"""

import os
import re
import subprocess
import sys
import tempfile
from concurrent.futures import ThreadPoolExecutor

import gdstk

PDK_DIR = os.path.abspath(sys.argv[1])
TECH = os.path.basename(PDK_DIR).removeprefix("ihp-")
IO_DIR = f"{PDK_DIR}/libs.ref/{TECH}_io"
GDS = f"{IO_DIR}/gds/{TECH}_io.gds"
LVS = f"{PDK_DIR}/libs.tech/klayout/tech/lvs/run_lvs.py"
RAILS = ["vdd", "vss", "iovdd", "iovss"]
IMPLICIT = f"--implicit_nets={','.join(RAILS)}"
BOUNDARY = (189, 4)
PIN_TEXT = 25

# name: (cell to check, changed subcircuit, pattern, replacement)
WRONG = {
    "swapped_pins": ("IOPadIn", "IOPadIn", r"XI0 p2c pad", "XI0 pad p2c"),
    "clamp_length": ("IOPadOut4mA", "Clamp_N2N2D", r"l=600\.0n", "l=500.0n"),
    "clamp_finger_missing": ("IOPadVdd", "Clamp_N43N43D4R", r"(?m)^MN0<172> .*\n", ""),
    "esd_diode_missing": ("IOPadIn", "DCNDiode", r"(?m)^DD0 .*\n", ""),
    "esd_diode_area": ("IOPadIn", "DCPDiode", r"a=35\.003p", "a=30.003p"),
    "level_shifter_net": ("IOPadTriOut4mA", "LevelUp", r"MN3 net4 i vss", "MN3 net4 net2 vss"),
    "bulk_on_vss": ("IOPadTriOut4mA", "LevelUp", r"vss sub! sg13_lv_nmos", "vss vss sg13_lv_nmos"),
    "tap_on_wrong_net": ("IOPadIOVss", "IOPadIOVss", r"XR1 vss sub!", "XR1 vdd sub!"),
    "tap_perimeter": ("IOPadVdd", "IOPadVdd", r"(XR0 vss sub! .*) P=\S+", r"\1 P=19.6u"),
}
WRONG_ROW = {
    "row_swapped_rails": (r"(XI3 .*)iovdd iovss", r"\1iovss iovdd"),
    "row_missing_cell": (r"XI3 .*\n", ""),
    "row_wrong_cell": (r"(XI.*IOPadOut)4mA", r"\g<1>16mA"),
    "row_clamp_tap_missing": (r"XR0 iovss sub! ptap1 A=55\.77.*\n", ""),
}


def change(text, pattern, replacement, subckt=None):
    """Return the CDL with a change in one subcircuit or everywhere."""
    start = text.index(f".SUBCKT {TECH}_{subckt} ") if subckt else 0
    end = text.index(".ENDS", start) if subckt else len(text)
    pattern = pattern if subckt else f"(?m)^{pattern}"
    body, count = re.subn(pattern, replacement, text[start:end])
    if count == 0:
        sys.exit(f"{pattern} is not in the CDL")
    return text[:start] + body + text[end:]


def write_row(cells, cdl, gds_path, gap_at=None):
    """Write a row of cells with its pins and return the CDL of the row."""
    library = gdstk.read_gds(GDS)
    by_name = {cell.name: cell for cell in library.cells}
    pins = {m[1]: m[2].split() for m in re.finditer(r"(?m)^\.SUBCKT (\S+) (.*)$", cdl)}
    row = library.new_cell("row")
    ports, calls, left = list(RAILS), [], 0
    for index, name in enumerate(f"{TECH}_{cell}" for cell in cells):
        cell = by_name[name]
        frame = [p for p in cell.get_polygons(layer=BOUNDARY[0], datatype=BOUNDARY[1])]
        x_min = min(p.bounding_box()[0][0] for p in frame)
        x_max = max(p.bounding_box()[1][0] for p in frame)
        left += 10 if index == gap_at else 0
        row.add(gdstk.Reference(cell, (left - x_min, 0)))
        net = {pin: pin if pin in RAILS else f"{pin}_{index}" for pin in pins[name]}
        for label in cell.labels:
            if label.texttype == PIN_TEXT and label.text in net:
                origin = (label.origin[0] + left - x_min, label.origin[1])
                row.add(gdstk.Label(net[label.text], origin, layer=label.layer, texttype=PIN_TEXT))
        ports += [n for n in net.values() if n not in RAILS]
        calls.append(f"XI{index} {' '.join(net.values())} / {name}")
        left += x_max - x_min
    library.write_gds(gds_path)
    return "\n".join([cdl, f".SUBCKT row {' '.join(ports)}", *calls, ".ENDS", ""])


def lvs(run_dir, name, cell, cdl, *options, layout=GDS):
    """Run one LVS and return PASS, FAIL or ERROR."""
    netlist = f"{run_dir}/{name}.cdl"
    with open(netlist, "w", encoding="utf-8") as file:
        file.write(cdl)
    log = subprocess.run(
        [sys.executable, LVS, f"--layout={layout}", f"--netlist={netlist}", f"--topcell={cell}",
         f"--run_dir={run_dir}/{name}", "--run_mode=deep", "--global_nets=sub!", *options],
        stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True, check=False).stdout
    if "Congratulations! Netlists match" in log:
        return "PASS"
    return "FAIL" if "Netlists don't match" in log else "ERROR"


def main():
    """Run all checks and return the exit status."""
    with open(f"{IO_DIR}/cdl/{TECH}_io.cdl", encoding="utf-8") as file:
        cdl = file.read()
    cells = re.findall(rf"(?m)^\.SUBCKT {TECH}_((?:IOPad|Corner|Filler|Powercut)\w*) ", cdl)
    jobs = [("PASS", cell, cell, cdl) for cell in cells]
    jobs += [("FAIL", name, cell, change(cdl, pattern, new, subckt))
             for name, (cell, subckt, pattern, new) in WRONG.items()]
    failed = 0
    with tempfile.TemporaryDirectory() as run_dir, \
            ThreadPoolExecutor(min(8, os.cpu_count() or 1)) as pool:
        runs = [(expected, name, pool.submit(lvs, run_dir, name, f"{TECH}_{cell}", text, IMPLICIT))
                for expected, name, cell, text in jobs]
        row, gap = f"{run_dir}/row.gds", f"{run_dir}/row_gap.gds"
        # A corner joins the rails on one side only, a power cut ends them
        row_cells = [cell for cell in cells if not cell.startswith("Powercut")]
        row_cells.sort(key=lambda cell: not cell.startswith("Corner"))
        row_cdl = write_row(row_cells, cdl, row)
        write_row(row_cells, cdl, gap, gap_at=5)
        rows = [("PASS", "row", row_cdl, row), ("FAIL", "row_gap_in_rails", row_cdl, gap)]
        rows += [("FAIL", name, change(row_cdl, *rule), row) for name, rule in WRONG_ROW.items()]
        runs += [(expected, name, pool.submit(lvs, run_dir, name, "row", text, layout=layout))
                 for expected, name, text, layout in rows]
        for expected, name, run in runs:
            print(f"{name}: expected {expected}, got {run.result()}", flush=True)
            failed += run.result() != expected
    print(f"{len(runs)} checks, {failed} failed")
    return 1 if failed or not cells else 0


if __name__ == "__main__":
    sys.exit(main())
