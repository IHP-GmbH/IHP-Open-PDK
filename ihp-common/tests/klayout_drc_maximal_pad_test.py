#!/usr/bin/env python3
# ==========================================================================
# Copyright 2027 IHP PDK Authors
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

"""Check the pad rules of the maximal KLayout DRC deck.

Each case is a cell of its own with the rule it must or must not report.
Other rules may report the cell too. All cells run flat and deep.

Usage: klayout_drc_maximal_pad_test.py <PDK directory>
"""

import subprocess
import sys
import tempfile
from pathlib import Path

import klayout.db as kdb
import klayout.rdb as rdb

G2, C5 = "ihp-sg13g2", "ihp-sg13cmos5l"
ACTIV, GATPOLY, PSD, TRANS, SALBLOCK = (1, 0), (5, 0), (14, 0), (26, 0), (28, 0)
EDGESEAL, RES, EXTBLOCK, RECOG_DIODE, RECOG_ESD = (39, 0), (24, 0), (111, 0), (99, 31), (99, 30)
# opening and dfpad of bond pads, solder bumps and copper pillars
PADS = [((9, 0), (41, 0)), ((9, 36), (41, 36)), ((9, 35), (41, 35)), ((9, 0), (41, 36))]
# top metal, metal below and the via between them with its width
TOP = {G2: ((134, 0), (126, 0), (133, 0), 0.9), C5: ((126, 0), (50, 0), (125, 0), 0.42)}


def cases(pdk):
    """Return rule, reported or not, and shapes of each case."""
    top, below, via, size = TOP[pdk]
    for opening, dfpad in PADS:
        for reported, width in ((False, 150), (True, 150.005)):
            yield ("Pad.a1", reported,
                   [(opening, 0, 0, width, 160), (dfpad, -3, -3, width + 3, 163)])
        pad = [(opening, 0, 0, 60, 60), (dfpad, -20, -20, 80, 80), (top, -20, -20, 80, 80)]
        for reported, space in ((False, 7.5), (True, 7.495), (True, 0), (True, -5), (True, -30)):
            yield ("Pad.d", reported,
                   [*pad, (EDGESEAL, 60 + space, 0, 64 + space, 60),
                    (ACTIV, 60 + space, 0, 64 + space, 60)])
        for reported, space in ((False, 11.2), (True, 11.195), (True, 0), (True, -2), (True, -30)):
            yield "Pad.d1R", reported, [*pad, (ACTIV, 60 + space, 0, 64 + space, 4)]
        if pdk == G2:
            for reported, space in ((False, 1.4), (True, 1.395), (True, 0), (True, -0.2), (True, -3)):
                right = 75 - space
                yield ("Pad.gR", reported,
                       [*pad, (below, 65, 20, 75, 30), (via, right - size, 24, right, 24 + size)])
            yield "Pad.gR", True, [*pad, (via, 70, 24, 70 + size, 24 + size)]
        for reported, left in ((False, 60), (False, 65), (True, 60 - size), (True, 30)):
            yield ("Pad.kR", reported,
                   [*pad, (below, 10, 10, 79, 50), (via, left, 24, left + size, 24 + size)])
        for reported, x in ((True, 20), (True, 59.5), (False, 70)):
            for device in devices(pdk, x):
                yield "Pad.jR", reported, [*pad, *device]
        yield "Pad.jR", False, [*pad, (GATPOLY, 20, 20, 21, 25), (RECOG_DIODE, 30, 20, 31, 25)]


def devices(pdk, x):
    """Devices with their left side at x."""
    resistor = [(GATPOLY, x, 20, x + 1, 25), (EXTBLOCK, x - 0.2, 19.8, x + 1.2, 25.2)]
    yield [(ACTIV, x, 20, x + 2, 21), (GATPOLY, x + 0.2, 19.7, x + 0.4, 21.3)]
    yield [*resistor, (RES, x, 21, x + 1, 24)]
    yield [*resistor, (PSD, x - 0.2, 19.8, x + 1.2, 25.2), (SALBLOCK, x - 0.3, 21, x + 1.3, 24)]
    yield [(ACTIV, x, 20, x + 2, 22), (RECOG_DIODE, x - 0.1, 19.9, x + 2.1, 22.1)]
    yield [(ACTIV, x, 20, x + 2, 22), (RECOG_ESD, x - 0.1, 19.9, x + 2.1, 22.1)]
    if pdk == G2:
        yield [(TRANS, x, 20, x + 2, 22)]
        yield [((36, 0), x, 20, x + 5, 25)]


def reported_rules(deck, gds, mode):
    """Run the deck and return the rule and the case of each marker."""
    with tempfile.TemporaryDirectory() as tmp:
        report = Path(tmp) / "cases.lyrdb"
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
    boxes = [(inst.dbbox().enlarged(10, 10), inst.cell.name)
             for inst in layout.top_cell().each_inst()]
    found = set()
    for item in database.each_item():
        rule = database.category_by_id(item.category_id()).name()
        cell = database.cell_by_id(item.cell_id()).name()
        if cell != "TOP":  # deep mode reports a marker in the cell of its shapes
            found.add((rule, cell))
            continue
        for value in item.each_value():
            if value.is_edge_pair():
                center = value.edge_pair().bbox().center()
            elif value.is_polygon():
                center = value.polygon().bbox().center()
            elif value.is_edge():
                center = value.edge().bbox().center()
            else:
                continue
            found.update((rule, name) for box, name in boxes if box.contains(center))
    return found


def main():
    pdk_dir = Path(sys.argv[1]).resolve()
    pdk = pdk_dir.name
    deck = pdk_dir / "libs.tech/klayout/tech/drc/rule_decks" / f"{pdk[4:]}_maximal.drc"

    layout = kdb.Layout()
    layout.dbu = 0.001
    top = layout.create_cell("TOP")
    expected = {}
    for number, (rule, reported, shapes) in enumerate(cases(pdk)):
        cell = layout.create_cell(f"case{number}")
        for layer, *box in shapes:
            if isinstance(box[0], str):
                shape = kdb.DText(*box)
            elif isinstance(box[0], list):
                shape = kdb.DPolygon([kdb.DPoint(*point) for point in box[0]])
            else:
                shape = kdb.DBox(*box)
            cell.shapes(layout.layer(*layer)).insert(shape)
        origin = kdb.DVector(500 * (number % 16), 500 * (number // 16))
        top.insert(kdb.DCellInstArray(cell, kdb.DTrans(origin)))
        expected[cell.name] = (rule, reported, shapes)

    failures = 0
    with tempfile.TemporaryDirectory() as tmp:
        gds = Path(tmp) / "cases.gds"
        layout.write(str(gds))
        for mode in ("flat", "deep"):
            found = reported_rules(deck, gds, mode)
            for cell, (rule, reported, shapes) in expected.items():
                if ((rule, cell) in found) != reported:
                    failures += 1
                    print(f"FAIL {mode} {rule}: must {'' if reported else 'not '}be reported: "
                          f"{shapes}")
    if failures:
        sys.exit(f"{failures} of {2 * len(expected)} checks failed.")
    print(f"All {2 * len(expected)} checks passed.")


if __name__ == "__main__":
    main()
