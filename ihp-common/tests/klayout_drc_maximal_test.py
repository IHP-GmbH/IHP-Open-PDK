#!/usr/bin/env python3
# ==========================================================================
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
# ==========================================================================

"""Check rules of the maximal KLayout DRC deck.

run_regression.py runs the rule tables only, so it never reaches this deck.
Each case here is drawn twice in a cell of its own, once just below the limit
and once on it. The rule must report the first one and must not
report the second one. Other rules may report both.

Usage: klayout_drc_maximal_test.py <PDK directory>
"""

import subprocess
import sys
import tempfile
from pathlib import Path

import klayout.db as kdb
import klayout.rdb as rdb

ACTIV, GATPOLY, CONT, PSD, NWELL = (1, 0), (5, 0), (6, 0), (14, 0), (31, 0)
DIGIBND = (16, 0)
VIA3, VIA4, TOPVIA1 = (49, 0), (66, 0), (125, 0)
SLIT = {2: (10, 24), 3: (30, 24), 4: (50, 24), 5: (67, 24)}

ACT = (ACTIV, 0, 0, 2, 2)
BAR = (CONT, 1, 1, 1.16, 1.34)


def slit_case(metal, via, size, space):
    """A slit in the metal with a via beside it."""
    return [(SLIT[metal], 0, 0, 3, 10), (via, 3 + space, 4, 3 + space + size, 4 + size)]


def nwell_case(space):
    """N+Activ beside an NWell with an inner corner. The tie below the corner is legal."""
    return [(NWELL, 0, 0, 6, 2), (NWELL, 0, 2, 3, 5), (ACTIV, 1, 1, 5, 1.76),
            (ACTIV, 6 + space, 0, 8 + space, 1)]


def digi_case(enclosure, digibnd_end=3):
    """A Cont with Activ on its left side at the given enclosure, inside DigiBnd."""
    return [(DIGIBND, -1, -1, digibnd_end, 3), (ACTIV, 1 - enclosure, 0, 2, 2),
            (CONT, 1, 1, 1.16, 1.16)]


# rule, PDKs with the rule, shapes at the given space, space that fails, limit
BOTH = ("ihp-sg13g2", "ihp-sg13cmos5l")
CASES = [
    ("CntB.g1", BOTH, lambda s: [ACT, BAR, (PSD, 1.16 + s, 0, 3, 2)], 0.085, 0.09),
    ("CntB.g1", BOTH, lambda s: [ACT, BAR, (PSD, 1.16 + s, 0, 3, 2)], 0.05, 0.09),
    ("CntB.g1", BOTH, lambda s: [ACT, BAR, (PSD, 0, 1.34 + s, 2, 3)], 0.085, 0.09),
    ("CntB.g1", BOTH, lambda s: [ACT, BAR, (PSD, 1.16 + s, 0, 3, 2)], 0, 0.09),
    # pSD beyond the corner of the ContBar, and pSD that starts at its end
    ("CntB.g1", BOTH, lambda s: [ACT, BAR, (PSD, 1.16 + s, 1.34 + s, 2, 2)], 0.05, 0.09),
    ("CntB.g1", BOTH, lambda s: [ACT, BAR, (PSD, 1.16 + s, 1.34, 2, 2)], 0.05, 0.09),
    ("Cnt.c.Digi", ("ihp-sg13cmos5l",), digi_case, 0.045, 0.05),
    ("Cnt.c.Digi", ("ihp-sg13cmos5l",), digi_case, -0.03, 0.05),
    # DigiBnd ends in the middle of the Cont and 20 nm beside it
    ("Cnt.c.Digi", ("ihp-sg13cmos5l",), lambda s: digi_case(s, 1.08), 0.045, 0.05),
    ("Cnt.c.Digi", ("ihp-sg13cmos5l",), lambda s: digi_case(s, 1.18), 0.045, 0.05),
    ("NW.d", BOTH, nwell_case, 0.305, 0.31),
    ("NW.d", BOTH, nwell_case, -0.5, 0.31),
    ("CntB.f", BOTH, lambda s: [ACT, BAR, (GATPOLY, 1.16 + s, -1, 1.5, 3)], 0.105, 0.11),
    ("Slt.h2.M2", BOTH, lambda s: slit_case(2, (29, 0), 0.19, s), 0.295, 0.3),
    ("Slt.h2.M4", BOTH, lambda s: slit_case(4, VIA3, 0.19, s), 0.295, 0.3),
    ("Slt.h2.M4", ("ihp-sg13g2",), lambda s: slit_case(4, VIA4, 0.19, s), 0.295, 0.3),
    ("Slt.h2.M4", ("ihp-sg13cmos5l",), lambda s: slit_case(4, TOPVIA1, 0.42, s), 0.295, 0.3),
    ("Slt.h2.M5", ("ihp-sg13g2",), lambda s: slit_case(5, TOPVIA1, 0.42, s), 0.295, 0.3),
]


def reported_rules(deck, gds, mode):
    """Run the deck and return the rule and the case of each marker."""
    with tempfile.TemporaryDirectory() as tmp:
        report = Path(tmp) / "cases.lyrdb"
        # One thread, the cases are small
        result = subprocess.run(
            ["klayout", "-b", "-r", str(deck), "-rd", f"input={gds}", "-rd", "topcell=TOP",
             "-rd", f"report={report}", "-rd", f"log={tmp}/cases.log", "-rd", "thr=1",
             "-rd", "threads=1", "-rd", f"run_mode={mode}"],
            stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True)
        if result.returncode:
            print(result.stdout)
            sys.exit(f"{deck.name} stopped with an error in {mode} mode.")
        database = rdb.ReportDatabase("")
        database.load(str(report))

    layout = kdb.Layout()
    layout.read(str(gds))
    found = set()
    for item in database.each_item():
        rule = database.category_by_id(item.category_id()).name()
        cell = database.cell_by_id(item.cell_id()).name()
        if cell != "TOP":  # deep mode reports a marker in the cell of its shapes
            found.add((rule, cell))
            continue
        for value in item.each_value():
            if value.is_edge_pair():
                box = value.edge_pair().bbox()
            elif value.is_polygon():
                box = value.polygon().bbox()
            else:
                continue
            for inst in layout.top_cell().each_inst():
                if inst.dbbox().enlarged(10, 10).contains(box.center()):
                    found.add((rule, inst.cell.name))
    return found


def main():
    pdk_dir = Path(sys.argv[1]).resolve()
    pdk = pdk_dir.name
    deck = pdk_dir / "libs.tech/klayout/tech/drc/rule_decks" / f"{pdk[4:]}_maximal.drc"

    layout = kdb.Layout()
    layout.dbu = 0.001
    top = layout.create_cell("TOP")
    expected = {}
    for number, (rule, pdks, shapes, fail, limit) in enumerate(CASES):
        if pdk not in pdks:
            continue
        for column, (kind, space) in enumerate((("fail", fail), ("pass", limit))):
            cell = layout.create_cell(f"case{number}_{kind}")
            for layer, *box in shapes(space):
                cell.shapes(layout.layer(*layer)).insert(kdb.DBox(*box))
            origin = kdb.DVector(100 * column, 100 * number)
            top.insert(kdb.DCellInstArray(cell, kdb.DTrans(origin)))
            expected[cell.name] = (rule, kind, space)

    failures = 0
    with tempfile.TemporaryDirectory() as tmp:
        gds = Path(tmp) / "cases.gds"
        layout.write(str(gds))
        for mode in ("flat", "deep"):
            found = reported_rules(deck, gds, mode)
            for cell, (rule, kind, space) in expected.items():
                reported = (rule, cell) in found
                good = reported == (kind == "fail")
                failures += not good
                print(f"{'ok  ' if good else 'FAIL'} {mode} {rule:10} space {space:5} um: "
                      f"{'reported' if reported else 'not reported'}")
    if failures:
        sys.exit(f"{failures} of {2 * len(expected)} checks failed.")
    print(f"All {2 * len(expected)} checks passed.")


if __name__ == "__main__":
    main()
