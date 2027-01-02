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

"""Check rules of the maximal KLayout DRC deck on corners and on shapes that overlap.

Each case is a cell of its own with the rule it must or must not report.
Other rules may report the cell too. All cells run flat and deep.

Usage: klayout_drc_maximal_overlap_test.py <PDK directory>
"""

import subprocess
import sys
import tempfile
from pathlib import Path

import klayout.db as kdb
import klayout.rdb as rdb

G2, C5 = "ihp-sg13g2", "ihp-sg13cmos5l"
ACTIV, GATPOLY, CONT, NSD_BLOCK, PSD = (1, 0), (5, 0), (6, 0), (7, 21), (14, 0)
PASSIV, TRANS, SALBLOCK, NWELL, NBULAY = (9, 0), (26, 0), (28, 0), (31, 0), (32, 0)
EMWIND, EDGESEAL, PWELL_BLOCK, TEXT, METAL2_PIN = (33, 0), (39, 0), (46, 21), (63, 0), (10, 2)
METAL = {"M1": 8, "M2": 10, "M3": 30, "M4": 50, "M5": 67, "TM1": 126, "TM2": 134}
METALS = {G2: list(METAL), C5: ["M1", "M2", "M3", "M4", "TM1"]}
CUT = {"Cont": 6, "Via1": 19, "Via2": 29, "Via3": 49, "Via4": 66, "TopVia1": 125, "TopVia2": 133}
CUTS = {G2: list(CUT), C5: ["Cont", "Via1", "Via2", "Via3", "TopVia1"]}
SEAL = {"Activ": 1, "Metal1": 8, "Metal2": 10, "Metal3": 30, "Metal4": 50,
        "Metal5": 67, "TopMetal1": 126, "TopMetal2": 134}
SEALS = {G2: list(SEAL), C5: ["Activ", "Metal1", "Metal2", "Metal3", "Metal4", "TopMetal1"]}

# The shapes of a case are boxes (layer, left, bottom, right, top), polygons (layer, points)
# and texts (layer, string, x, y).


def ring(layer, left, bottom, right, top, width):
    """A ring around the box."""
    return [(layer, left - width, bottom - width, left, top + width),
            (layer, left, bottom - width, right, bottom), (layer, left, top, right, top + width),
            (layer, right, bottom - width, right + width, top + width)]


def npn(*shapes):
    """An npn13G2 with substrate tie and Activ, Cont and nSD:block inside of TRANS."""
    return [(TRANS, -1.2, -1.2, 1.2, 2.1), (EMWIND, -0.035, 0, 0.035, 0.9),
            (METAL2_PIN, -0.5, 0, 0.5, 0.5), (TEXT, "E", 0, 0.1), (TEXT, "npn13G2", 0, 0.3),
            (ACTIV, -0.5, -0.5, 0.5, 1.4), (CONT, 0.2, 0, 0.36, 0.9),
            (NSD_BLOCK, -1, -1, 1, 1.9),
            *ring(ACTIV, -2.6, -2.6, 2.6, 3.5, 1), *ring(PSD, -2.4, -2.4, 2.4, 3.3, 1.4), *shapes]


def cases(pdk):
    """Return rule, reported or not, and shapes of each case."""
    for metal in METALS[pdk]:
        plate, slit = (METAL[metal], 0), (METAL[metal], 24)
        corner = [(-20, -20), (-20, 15), (0, 15), (0, 0), (15, 0), (15, -20)]
        # distance of the slit corner to the inner corner of the metal
        for reported, x, y in ((False, 0.71, 0.71), (True, 0.705, 0.705), (False, 0.6, 0.8),
                               (True, 0.6, 0.795), (True, 0.005, 0.005), (True, 0, 0)):
            yield (f"Slt.f.{metal}", reported,
                   [(plate, corner), (slit, -x - 4, -y - 4, -x, -y)])
        # a bevelled corner, 1.0076 and 0.9970 um away
        for reported, low in ((False, 2.215), (True, 2.205)):
            yield (f"Slt.f.{metal}", reported,
                   [(plate, [(3, 0), (0, 3), (0, 20), (20, 20), (20, 0)]),
                    (slit, low, low, low + 5, low + 5)])

    for cut in CUTS[pdk]:
        for reported, left in ((False, 1.3), (True, 1.295), (True, 0), (True, -0.05), (True, -5)):
            yield (f"Seal.d.{cut}", reported,
                   [(EDGESEAL, -10, 0, 20, 10), (ACTIV, 0, 0, 20, 10),
                    ((CUT[cut], 0), left, 2, left + 0.9, 8)])
    for name in SEALS[pdk]:
        for reported, space in ((False, 1), (True, 0.995), (True, 0), (True, -2), (True, -6)):
            yield (f"Seal.f.{name}", reported,
                   [*ring(PASSIV, 0, 0, 60, 60, 4.2),
                    *ring(EDGESEAL, 4.2 + space, 4.2 + space, 55.8 - space, 55.8 - space, 4.2),
                    *ring((SEAL[name], 0), 4.2 + space, 4.2 + space, 55.8 - space, 55.8 - space,
                          4.2)])

    # LU.a: the far corner of the P+Activ seen from the corner of the tie
    tie = [(ACTIV, -1, -1, 0, 0), (CONT, -0.6, -0.6, -0.44, -0.44)]
    for reported, x, y in ((False, 20, 0.3), (True, 20.005, 0.3), (False, 14.14, 14.14),
                           (True, 14.5, 14.5), (True, 20, 20), (False, 18.4, 7.6),
                           (True, 20, 9)):
        yield ("LU.a", reported,
               [*tie, (ACTIV, x - 0.3, y - 0.3, x, y), (PSD, x - 0.6, y - 0.6, x + 0.3, y + 0.3),
                (NWELL, -2, -2, x + 1, y + 1)])
    # the way through the NWell counts, not the one across a gap
    far = [*tie, (ACTIV, 11.7, 0, 12, 0.3), (PSD, 11.4, -0.3, 12.3, 0.6)]
    yield "LU.a", False, [*far, (NWELL, -2, -2, 13, 14)]
    yield "LU.a", True, [*far, (NWELL, -2, -2, 1, 14), (NWELL, 11, -2, 13, 14),
                         (NWELL, -2, 12, 13, 14)]

    if pdk == G2:
        rules = (("npnG2.d.PWell_block", PWELL_BLOCK), ("npnG2.d.nBuLay", NBULAY),
                 ("npnG2.d.nSD_block", NSD_BLOCK), ("npnG2.d1", GATPOLY), ("npnG2.d2", SALBLOCK),
                 ("npnG2.e", CONT), ("npnG2.d.N_Activ", ACTIV))
        for rule, layer in rules:
            yield rule, False, npn()
            for left in (1.195, 1, -3):  # across the edge
                yield rule, True, npn((layer, left, 1.95, 1.5, 2.05))
            if layer not in (ACTIV, CONT, NSD_BLOCK):
                yield rule, True, npn((layer, 0.5, 0.5, 1, 1))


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
