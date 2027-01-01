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

"""Check slit, filler, LBE and copper pillar rules of the maximal KLayout DRC deck.

Each case is a cell of its own with the rule it must or must not report.
Other rules may report the cell too. All cells run flat and deep.

Usage: klayout_drc_maximal_beol_test.py <PDK directory>
"""

import subprocess
import sys
import tempfile
from math import cos, pi, sin
from pathlib import Path

import klayout.db as kdb
import klayout.rdb as rdb

G2, C5 = "ihp-sg13g2", "ihp-sg13cmos5l"
ACTIV, CONT, PASSIV, PASSIV_PILLAR, TRANS, IND = (1, 0), (6, 0), (9, 0), (9, 35), (26, 0), (27, 0)
EDGESEAL, MIM, LBE = (39, 0), (36, 0), (157, 0)
DFPAD, DFPAD_PILLAR, DFPAD_BUMP = (41, 0), (41, 35), (41, 36)
VIA1, VIA2, VIA3, VIA4, TOPVIA1, TOPVIA2 = (19, 0), (29, 0), (49, 0), (66, 0), (125, 0), (133, 0)
METAL = {"M1": 8, "M2": 10, "M3": 30, "M4": 50, "M5": 67, "TM1": 126, "TM2": 134}
METALS = {G2: list(METAL), C5: ["M1", "M2", "M3", "M4", "TM1"]}
# slit rule, metal, space, cuts above and below the metal with their width
CUTS = {
    G2: [("Slt.h1", "M1", 0.3, {CONT: 0.16, VIA1: 0.19}),
         ("Slt.h2.M2", "M2", 0.3, {VIA1: 0.19, VIA2: 0.19}),
         ("Slt.h2.M3", "M3", 0.3, {VIA2: 0.19, VIA3: 0.19}),
         ("Slt.h2.M4", "M4", 0.3, {VIA3: 0.19, VIA4: 0.19}),
         ("Slt.h2.M5", "M5", 0.3, {VIA4: 0.19, TOPVIA1: 0.42}),
         ("Slt.h3", "TM1", 1.0, {TOPVIA1: 0.42, TOPVIA2: 0.9}),
         ("Slt.h4", "TM2", 1.0, {TOPVIA2: 0.9})],
    C5: [("Slt.h1", "M1", 0.3, {CONT: 0.16, VIA1: 0.19}),
         ("Slt.h2.M2", "M2", 0.3, {VIA1: 0.19, VIA2: 0.19}),
         ("Slt.h2.M3", "M3", 0.3, {VIA2: 0.19, VIA3: 0.19}),
         ("Slt.h2.M4", "M4", 0.3, {VIA3: 0.19}),
         ("Slt.h3", "TM1", 1.0, {TOPVIA1: 0.42})],
}


def circle(x, y, radius):
    """A circle of 64 corners on a grid of 5 nm."""
    return [(round((x + radius * cos(pi * i / 32)) / 0.005) * 0.005,
             round((y + radius * sin(pi * i / 32)) / 0.005) * 0.005) for i in range(64)]


def inductor_cases(pdk):
    """The slit rules do not apply inside IND, also not to a part of a shape."""
    for metal in METALS[pdk]:
        number = METAL[metal]
        plate, hole, inside = (number, 0), (number, 24), (IND, -20, -50, 50, 50)
        errors = {
            f"Slt.a.{metal}": [(plate, -5, -5, 20, 25), (hole, 0, 0, 2.795, 10)],
            f"Slt.b.{metal}": [(plate, -3, -3, 20, 25), (hole, 0, 0, 3, 20.005)],
            f"Slt.c.{metal}": [(plate, 0, -20, 30.5, 20)],
            f"Slt.f.{metal}": [(plate, -0.5, -3, 20, 13), (hole, 0, 0, 3, 10)],
        }
        for rule, shapes in errors.items():
            yield rule, True, shapes
            yield rule, False, [*shapes, inside]
        # IND ends exactly at the error, then in the middle of it
        yield f"Slt.f.{metal}", False, [*errors[f"Slt.f.{metal}"], (IND, -0.5, -3, 20, 13)]
        yield f"Slt.f.{metal}", True, [*errors[f"Slt.f.{metal}"], (IND, -0.25, -3, 20, 13)]
        # a slit that crosses the border: no error, error inside, error outside
        across = [(plate, -40, -3, 40, 13), (hole, -3, 0, 3, 10), (IND, -50, -50, 0, 50)]
        for rule in (f"Slt.a.{metal}", f"Slt.b.{metal}", f"Slt.f.{metal}"):
            yield rule, False, across
        yield f"Slt.f.{metal}", False, [(plate, -3.5, -3, 40, 13), *across[1:]]
        yield f"Slt.f.{metal}", True, [(plate, -40, -3, 3.5, 13), *across[1:]]
        # only the part of the plate outside of IND counts
        yield f"Slt.c.{metal}", False, [(plate, 0, 0, 60, 60), (IND, -5, -5, 30, 65)]
        yield f"Slt.c.{metal}", True, [(plate, 0, 0, 61, 60), (IND, -5, -5, 30, 65)]
        # a pad needs no slits, but 30 um of metal beside it is the limit
        for dfpad in (DFPAD, DFPAD_PILLAR, DFPAD_BUMP):
            yield f"Slt.c.{metal}", False, [(plate, 0, 0, 90, 60), (dfpad, 0, 0, 60, 60)]
            yield f"Slt.c.{metal}", True, [(plate, 0, 0, 91, 60), (dfpad, 0, 0, 60, 60)]
    for metal in ("M5", "TM1") if pdk == G2 else ():
        for reported, left in ((False, 3.6), (True, 3.595)):
            shapes = slit(metal, (MIM, left, 0, left + 2, 2))
            yield f"Slt.g.{metal}", reported, shapes
            yield f"Slt.g.{metal}", False, [*shapes, (IND, -10, -10, 20, 20)]
    for rule, metal, space, cuts in CUTS[pdk]:
        for cut, size in cuts.items():
            for left in (3, 2.995 + space, 1):
                shapes = slit(metal, (cut, left, 4, left + size, 4 + size))
                yield rule, False, [*shapes, (IND, -10, -10, 20, 20)]
                yield rule, True, [*shapes, (IND, -10, -10, -1, 20)]
            # a slit across the border with a cut on both sides
            for border, reported in ((10, False), (1, True)):
                yield rule, reported, slit(metal, (cut, 3.1, 4, 3.1 + size, 4 + size),
                                           (IND, -10, -10, border, 20))


def slit(metal, *shapes):
    """A slit of 3 um x 10 um with 3 um of metal around it."""
    number = METAL[metal]
    return [((number, 0), -3, -3, 6, 13), ((number, 24), 0, 0, 3, 10), *shapes]


def cases(pdk):
    """Return rule, reported or not, and shapes of each case."""
    for rule, metal, space, cuts in CUTS[pdk]:
        for cut, size in cuts.items():
            for reported, left in ((False, 3 + space), (True, 2.995 + space), (True, 3),
                                   (True, 2.9), (True, 1)):
                yield rule, reported, slit(metal, (cut, left, 4, left + size, 4 + size))
    if pdk == C5:
        yield "Slt.h2.M4", True, slit("M4", (TOPVIA1, 2.9, 4, 3.32, 4.42))
    for metal in METALS[pdk]:
        number = METAL[metal]
        for reported, end in ((False, 1), (True, 0.995), (True, 0), (True, -0.005), (True, -1)):
            yield (f"Slt.f.{metal}", reported,
                   [((number, 0), -3, -3, 3 + end, 13), ((number, 24), 0, 0, 3, 10)])
        yield f"Slt.f.{metal}", True, [((number, 24), 0, 0, 3, 10)]
        for reported, width in ((False, 20), (True, 20.005)):
            yield f"Slt.b.{metal}", reported, [((number, 24), 0, 0, 3, width)]
    if pdk == G2:
        for metal in METAL:
            space, size = (4.9, 5) if metal.startswith("T") else (1, 2)
            for reported, left in ((False, space), (True, space - 0.005), (True, 0), (True, -1),
                                   (True, -size - 1)):
                yield (f"{metal}Fil.d", reported,
                       [(TRANS, -20, -5, 0, 15), ((METAL[metal], 22), left, 0, left + size, size)])
    yield "LBE.b2", False, [(LBE, 0, 0, 150, 200)]
    yield "LBE.b2", True, [(LBE, 0, 0, 150, 199.995)]
    for rule, layer, space in (("LBE.e.dfPad", DFPAD, 50), ("LBE.e.Passiv", PASSIV, 50),
                               ("LBE.f", ACTIV, 30)):
        for reported, left in ((False, space), (True, space - 0.005), (True, 0), (True, -5),
                               (True, -100)):
            yield rule, reported, [(LBE, -200, 0, 0, 200), (layer, left, 50, left + 20, 70)]
    yield from inductor_cases(pdk)
    for reported, left in ((False, 30), (True, 29.995), (True, 0), (True, -5), (True, -40)):
        for ring in ([EDGESEAL], [EDGESEAL, ACTIV]):
            seal = [(layer, -60, -10, 0, 45) for layer in ring]
            pad = (left, 0, left + 35, 35)
            yield "Padc.d", reported, [*seal, (PASSIV_PILLAR, *pad), (DFPAD_PILLAR, *pad)]
            round_pad = circle(left + 17.5, 17.5, 17.5)
            yield "Padc.d", reported, [*seal, (PASSIV_PILLAR, round_pad), (DFPAD_PILLAR, *pad)]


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
        for layer, *shape in shapes:
            if len(shape) == 1:
                shape = kdb.DPolygon([kdb.DPoint(*point) for point in shape[0]])
            else:
                shape = kdb.DBox(*shape)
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
