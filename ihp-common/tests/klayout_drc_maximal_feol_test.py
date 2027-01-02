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

"""Check FEOL and device rules of the maximal KLayout DRC deck.

Each case is a cell of its own with the rule it must or must not report.
Other rules may report the cell too. All cells run flat and deep.

Usage: klayout_drc_maximal_feol_test.py <PDK directory>
"""

import subprocess
import sys
import tempfile
from pathlib import Path

import klayout.db as kdb
import klayout.rdb as rdb

G2, C5 = "ihp-sg13g2", "ihp-sg13cmos5l"
ACTIV, ACTIV_FILLER, GATPOLY, GATPOLY_FILLER = (1, 0), (1, 22), (5, 0), (5, 22)
CONT, NSD, NSD_BLOCK, PSD, TRANS = (6, 0), (7, 0), (7, 21), (14, 0), (26, 0)
RES, SALBLOCK, NWELL, NBULAY, EMWIND = (24, 0), (28, 0), (31, 0), (32, 0), (33, 0)
THICKGATEOX, PWELL_BLOCK, TEXT = (44, 0), (46, 21), (63, 0)
EXTBLOCK, RECOG_DIODE, METAL2_PIN = (111, 0), (99, 31), (10, 2)
SRAM, NBULAY_BLOCK = (25, 0), (32, 21)

# The shapes of a case are boxes (layer, left, bottom, right, top), polygons (layer, points)
# and texts (layer, string, x, y).


def ring(layer, left, bottom, right, top, width, gap=0):
    """A ring around the box, with a gap in the right side."""
    middle = (bottom + top) / 2
    return [(layer, left - width, bottom - width, left, top + width),
            (layer, left, bottom - width, right, bottom), (layer, left, top, right, top + width),
            (layer, right, bottom - width, right + width, middle - gap / 2),
            (layer, right, middle + gap / 2, right + width, top + width)]


def npn(length, *tie):
    """TRANS, emitter and labels of an npn13G2 with the given substrate tie."""
    return [(TRANS, -1.2, -1.2, 1.2, 1.2 + length), (EMWIND, -0.035, 0, 0.035, length),
            (METAL2_PIN, -0.5, 0, 0.5, 0.5), (TEXT, "E", 0, 0.1), (TEXT, "npn13G2", 0, 0.3), *tie]


def npn_tie(layer, gap=0):
    return ring(layer, -1.4, -1.4, 1.4, 2.3, 1, gap)


def resistor(psd=0.0, nsd=0.0, ext=0.18, space=0.2, width=0.5):
    """A Rhigh (without nSD a Rppd), pSD and nSD larger by the given values on the left side."""
    shapes = [(GATPOLY, 0, 0, width, 2),
              (SALBLOCK, -0.2, 0.23 + space, width + 0.2, 1.77 - space),
              (PSD, -0.18 - psd, -0.18, width + 0.18, 2.18),
              (CONT, 0.17, 0.07, 0.33, 0.23), (CONT, 0.17, 1.77, 0.33, 1.93)]
    if nsd is not None:
        shapes.append((NSD, -0.18 - nsd, -0.18, width + 0.18, 2.18))
    if ext is not None:
        shapes.append((EXTBLOCK, -ext, -ext, width + ext, 2 + ext))
    return shapes


def strip(layer, end, bevel=0.0):
    """A strip of 1 um width from y = -0.4 to the given end, with bevelled corners there."""
    return layer, [(1, -0.4), (1, end - bevel), (1 + bevel, end), (2 - bevel, end),
                   (2, end - bevel), (2, -0.4)]


def schottky(space):
    """schottky_nbl1 with the given space of PWell:block to the left side of the ContBar."""
    return [(ACTIV, -0.55, -0.4, 1.75, 2.3), (CONT, 0.45, 0.45, 0.75, 1.45),
            (PWELL_BLOCK, 0.45 - space, 0.2, 1, 1.7), (NSD_BLOCK, 0.05, 0.05, 1.15, 1.85),
            (SALBLOCK, 0, 0, 1.2, 1.9), (NBULAY, -0.55, -0.42, 1.75, 2.32),
            *ring(NWELL, 0.2, 0.2, 1, 1.7, 0.95), (THICKGATEOX, -2.5, -2.5, 3.7, 4.1),
            (RECOG_DIODE, -0.8, -0.8, 2, 2.7)]


def cases(pdk):
    """Return rule, reported or not, and shapes of each case."""
    gate = [(ACTIV, 0, 0, 1.65, 1), (GATPOLY, 0.6, -0.5, 1.05, 1.5)]
    for reported, left in ((False, 0.26), (True, 0.265), (True, 0.6), (True, 0.8)):
        yield "TGO.c", reported, gate + [(THICKGATEOX, left, -1, 2.5, 2)]
    for reported, left in ((False, 1.92), (True, 1.915), (True, 1.65)):
        yield "TGO.b", reported, [gate[0], (THICKGATEOX, left, -1, 4, 2)]
    for reported, end in ((False, -0.18), (True, -0.175), (True, 0), (True, 0.3)):
        yield "Gat.c", reported, [(ACTIV, 0, 0, 1.6, 1), (GATPOLY, 0.6, end, 0.73, 1.5)]
        yield ("GFil.j", reported,
               [(ACTIV_FILLER, 0, 0, 3, 2), (GATPOLY_FILLER, 1, end, 2, 2.5)])
    yield "Gat.c", False, [(ACTIV, 0, 0, 3, 1), (SRAM, -1, -1, 4, 2), (GATPOLY, 1, -0.2, 2, 0.7)]
    # both gate oxides have a rule of their own
    hv_gate = gate + [(THICKGATEOX, -1, -1, 3, 2)]
    for reported, left in ((False, 1.35), (True, 1.345), (True, 1.05), (True, 0.8)):
        yield "pSD.j", reported, gate + [(PSD, left, -1, 2.5, 2)]
        yield "pSD.j", False, hv_gate + [(PSD, left, -1, 2.5, 2)]
    for reported, left in ((False, 1.45), (True, 1.445), (True, 1.05), (True, 0.8)):
        yield "pSD.j1", reported, hv_gate + [(PSD, left, -1, 2.5, 2)]
        yield "pSD.j1", False, gate + [(PSD, left, -1, 2.5, 2)]
    # end caps with bevelled corners, strips and bends are right
    for rule, body, layer in (("Gat.c", ACTIV, GATPOLY), ("GFil.j", ACTIV_FILLER, GATPOLY_FILLER),
                              ("Sal.c", ACTIV, SALBLOCK), ("Sal.c", GATPOLY, SALBLOCK),
                              ("Rsil.c", GATPOLY, RES)):
        block = [(body, 0, 0, 6, 2), (EXTBLOCK, -1, -1, 7, 3)]
        plate = [(body, 0, 0, 6, 6)]
        yield rule, False, block + [strip(layer, 2.6, 0.2)]
        yield rule, True, block + [strip(layer, 1.7, 0.2)]
        yield rule, True, block + [strip(layer, 1.7, 0.5)]
        yield rule, True, block + [strip(layer, 1.7), (layer, 4, -0.4, 5, 2.4)]
        if layer in (SALBLOCK, GATPOLY_FILLER):
            yield rule, False, plate + [(layer, [(1, -0.4), (1, 2.5), (1.5, 3), (6.4, 3), (6.4, 2),
                                                 (2, 2), (2, -0.4)])]
            yield rule, False, plate + [(layer, [(1, -0.4), (1, 4), (5, 4), (5, -0.4), (4, -0.4),
                                                 (4, 3), (2, 3), (2, -0.4)])]
            yield rule, False, block + [(layer, [(1, -0.4), (1, 1), (1.5, 1.5), (1.5, 2.4),
                                                 (2.5, 2.4), (2.5, 1.1), (2, 0.6), (2, -0.4)])]
    for reported, left in ((False, 1.5), (True, 1.495), (True, 0), (True, -1), (True, -3.495)):
        yield ("AFil.i", reported,
               [(PWELL_BLOCK, -10, -10, 0, 10), (ACTIV_FILLER, left, -1, left + 2, 1)])
    yield "AFil.i", False, [(PWELL_BLOCK, -10, -10, 0, 10), (ACTIV_FILLER, -3.5, -1, -1.5, 1)]
    for layer in (ACTIV, GATPOLY):
        for reported, end in ((False, -0.2), (True, -0.195), (True, 0), (True, 0.3)):
            yield "Sal.c", reported, [(layer, 0, 0, 2, 1), (SALBLOCK, 0.5, end, 1.5, 1.5)]
    for reported, left in ((False, 0.2), (True, 0.195), (True, -0.08), (True, -0.16), (True, -0.5)):
        yield "Sal.e", reported, [(SALBLOCK, -2, -2, 0, 2), (CONT, left, 0, left + 0.16, 0.16)]
    for reported, wider in ((False, 0), (False, 0.1), (True, -0.005), (True, -0.1)):
        yield ("Rsil.c", reported,
               [(GATPOLY, 0, 0, 2, 3), (RES, -wider, 1, 2 + wider, 2), (EXTBLOCK, -1, -1, 3, 4)])
    for reported, psd, nsd in ((False, 0, 0), (True, 0.005, 0), (True, 0, 0.005)):
        yield "Rhi.b", reported, resistor(psd, nsd)
    implant = [(PSD, 0.68, -0.18, 5, 2.18), (NSD, 0.68, -0.18, 5, 2.18)]
    yield "Rhi.b", False, resistor() + implant
    yield "Rhi.b", True, resistor() + implant + [(ACTIV, 3, 0, 4, 1)]
    yield "Rhi.b", True, [(NSD, 0, 0, 2, 2)]
    yield "Rhi.b", True, [(NSD, 0, 0, 2, 2), (PSD, 0, 0, 2, 2)]
    # the limits of a resistor also apply without EXTBlock
    for reported, ext in ((False, 0.18), (True, 0.175), (True, 0), (True, -0.1), (True, None)):
        for enclosure, width, distance, nsd in (("Rppd.d", "Rppd.a", "Rppd.c", None),
                                                ("Rhi.e", "Rhi.a", "Rhi.d", 0)):
            yield enclosure, reported, resistor(nsd=nsd, ext=ext)
            yield width, False, resistor(nsd=nsd, ext=ext)
            yield width, True, resistor(nsd=nsd, ext=ext, width=0.49)
            yield distance, False, resistor(nsd=nsd, ext=ext)
            yield distance, True, resistor(nsd=nsd, ext=ext, space=0.3)
    for reported, ext in ((False, 0.18), (True, 0.175), (True, -0.1), (True, None)):
        shapes = [(GATPOLY, 0, 0, 2, 3), (RES, 0, 1, 2, 2)]
        if ext is not None:
            shapes.append((EXTBLOCK, -ext, -ext, 2 + ext, 3 + ext))
        yield "Rsil.e", reported, shapes
    for rule, nsd in (("Rppd.b", None), ("Rhi.c", 0)):
        yield rule, False, resistor(nsd=nsd)
        yield rule, True, resistor(nsd=nsd) + [(GATPOLY, 0, -0.5, 0.5, 0)]
    for reported, space in ((False, 0.2), (True, 0.195)):
        pitch = 0.16 + space
        yield ("Cnt.b1", reported,
               [(CONT, x * pitch, y * pitch, x * pitch + 0.16, y * pitch + 0.16)
                for x in range(5) for y in range(5)])
    yield "CntB.a", False, [(CONT, 0, 0, 0.16, 0.16)]
    yield "CntB.a", True, [(CONT, 0, 0, 0.155, 0.16)]
    if pdk == C5:
        return
    for reported, length in ((False, 6), (True, 6.005), (True, 6.05)):
        tie = [(ACTIV, 0, 0, 0.23 + length, 0.3), (CONT, 0.07, 0.07, 0.23, 0.23)]
        yield "LU.d", reported, tie + [(NWELL, -1, -1, 8, 2)]
        yield "LU.d1", reported, tie + [(PSD, -1, -1, 8, 2)]
        tie = [(ACTIV, -2, 0, 0.6 + length, 0.5), (GATPOLY, -0.8, -0.25, -0.3, 0.75),
               (CONT, 0.44, 0.15, 0.6, 0.31)]
        yield "LU.c", reported, tie + [(NWELL, -3, -2, 8, 2), (PSD, -3, -1, 1, 1)]
        yield "LU.c1", reported, tie + [(PSD, 1, -1, 8, 1)]
    for reported, left in ((False, 1.1), (True, 1.095), (True, -0.5), (True, -3)):
        yield "GFil.f", reported, [(TRANS, -5, -5, 0, 5), (GATPOLY_FILLER, left, 0, left + 1, 1)]
    good_tie = npn_tie(ACTIV) + npn_tie(PSD)
    for reported, length in ((False, 0.9), (True, 0.895), (True, 0.905)):
        yield "npn13G2.a", reported, npn(length, *good_tie)
    yield "npnG2.b", False, npn(0.9, *good_tie)
    yield "npnG2.b", True, npn(0.9)
    yield "npnG2.b", True, npn(0.9, *npn_tie(ACTIV, 0.3), *npn_tie(PSD, 0.3))
    yield "npnG2.b", True, npn(0.9, *npn_tie(ACTIV, 0.3), *npn_tie(PSD))
    small_tie = ring(ACTIV, 4, -1, 6, 1, 0.5) + ring(PSD, 4.2, -0.8, 5.8, 0.8, 0.9)
    yield "npnG2.b", False, npn(0.9, *good_tie, *small_tie)
    yield "npnG2.b", True, npn(0.9, *small_tie)
    wide_tie = ring(ACTIV, -8, -8, 8, 9, 0.5) + ring(PSD, -7.8, -7.8, 7.8, 8.8, 0.9)
    yield "npnG2.b", False, npn(0.9, *wide_tie, *small_tie)
    yield "npnG2.b", False, npn(0.9, *good_tie, (ACTIV, 2, -2, 5, -1), (PSD, 1.8, -2.2, 5.2, -0.8))
    yield "npnG2.d.NWell", False, npn(0.9, *good_tie, (NWELL, 2.41, -3, 6, 4))
    yield "npnG2.d.NWell", True, npn(0.9, *good_tie, (NWELL, 2.405, -3, 6, 4))
    yield "npnG2.d.NWell", True, npn(0.9, *good_tie, (NWELL, -4, 0, 4, 1))
    iso = [(ACTIV, 0, 0, 1, 1), (NBULAY, -3, -3, 4, 4)]
    yield "nmosi.d.ring", False, iso + ring(NWELL, -1, -1, 2, 2, 1)
    yield "nmosi.d.ring", True, iso + ring(NWELL, -1, -1, 2, 2, 1, 0.7)
    yield "nmosi.d.ring", True, iso
    yield "nmosi.d", False, iso + ring(NWELL, -1, -1, 2, 2, 0.62)
    yield "nmosi.d", True, iso + ring(NWELL, -1, -1, 2, 2, 0.615)
    # rings inside, beside and across each other
    deep, outer = (NBULAY, -12, -12, 12, 12), ring(NWELL, -9, -9, 9, 9, 1)
    inner = ring(NWELL, -3, -3, 3, 3, 1)
    beside = ring(NWELL, -9, -4, -1, 4, 1) + ring(NWELL, 0, -4, 9, 4, 1)
    across = ring(NWELL, -6, -5, 1, 5, 1) + ring(NWELL, -1, -5, 8, 5, 1)
    both = [(ACTIV, -5, 0, -4, 1), (ACTIV, 5, 0, 6, 1)]
    for rings in (outer, outer + inner, beside, across):
        yield "nmosi.d", False, [deep, *both, *rings]
        yield "nmosi.d.ring", False, [deep, *both, *rings]
    yield "nmosi.d.ring", True, [deep, *both, *inner]
    block = [(ACTIV, 0, 0, 3, 1), (NBULAY, -3, -3, 6, 4), *ring(NWELL, -1, -1, 4, 2, 1),
             (NSD_BLOCK, 1, -0.5, 2, 1.5)]
    for reported, overlap in ((False, 0.15), (True, 0.145), (True, -0.2)):
        yield ("nmosi.g", reported,
               block + [(SALBLOCK, 1 - overlap, -0.7, 2 + overlap, 1.7)])
    yield "nmosi.g", True, block + [(SALBLOCK, 1, -0.7, 2, 1.7)]
    yield "nmosi.g", True, block
    for reported, left in ((False, 1), (True, 0.995), (True, 0), (True, -1)):
        yield "NBLB.c", reported, [(NBULAY, 0, 0, 9, 9), (NBULAY_BLOCK, left, 1, 4, 4)]
    yield "NBLB.c", False, [*ring(NBULAY, 0, 0, 6, 6, 2), (NBULAY_BLOCK, 0, 0, 6, 6)]
    yield "NBLB.c", False, [(NWELL, 0, 0, 9, 9), (NBULAY_BLOCK, 2, 2, 7, 7)]
    yield "NBLB.c", True, [(NWELL, 0, 0, 9, 9), (NBULAY_BLOCK, 1.5, 2, 7, 7)]
    yield "NBLB.c", False, [(NWELL, 0, 0, 9, 9), (NBULAY_BLOCK, -1, -1, 10, 10)]
    # the edge of a drawn nBuLay inside of the generated one does not count
    for drawn in ([], [(NBULAY, -1, 0, 9, 9)], [(NBULAY, 0, 0, 9, 9)]):
        yield ("NBLB.c", False,
               [(NWELL, -4, -4, 12, 12), (NBULAY_BLOCK, 0, 2, 3, 5), *drawn])
    block, drawn = (NBULAY_BLOCK, 0, 2, 3, 5), (NBULAY, 0, 0, 9, 9)
    yield "NBLB.c", True, [block, drawn]
    yield "NBLB.c", True, [block, (NWELL, -1, -1, 10, 10)]
    yield "NBLB.c", False, [block, drawn, (NWELL, -3, -1, 10, 10)]
    for reported, space in ((False, 0.25), (True, 0.245), (True, 0.255), (True, -0.1)):
        yield "Sdiod.a", reported, schottky(space)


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
