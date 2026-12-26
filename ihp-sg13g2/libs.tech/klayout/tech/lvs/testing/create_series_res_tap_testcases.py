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
"""Draws the layouts of testcases/manual_tests/series_res_tap_checks.

A divider of three rhigh in series, P - n1 - n2 - VSS, and one sg13g2_inv_4
whose input is the tap. The schematic has the tap at n2. The files are checked
in; run this only when the geometry has to change:

    PDK_ROOT=<folder with ihp-sg13g2> klayout -zz -r create_series_res_tap_testcases.py
"""

import importlib
import os
import sys
from pathlib import Path

PDK = Path(os.environ["PDK_ROOT"]) / "ihp-sg13g2"
PYTHON = PDK / "libs.tech/klayout/python"
sys.path[:0] = [str(PYTHON), str(PYTHON / "pycell4klayout-api/source/python")]

import pya  # noqa: E402

importlib.import_module("sg13g2_pycell_lib")

OUT = Path(__file__).resolve().parent / "testcases/manual_tests/series_res_tap_checks"
INV = "sg13g2_inv_4"
METAL1, VIA1, METAL2 = 8, 19, 10


def draw(kind, lib, std):
    ly = pya.Layout()
    ly.dbu = 0.001
    ly.technology_name = lib.technologies()[0]
    top = ly.create_cell("divider")

    def box(layer, x1, y1, x2, y2, cell=top):
        cell.shapes(ly.layer(layer, 0)).insert(pya.DBox(x1, y1, x2, y2))

    def label(text, x, y):
        shape = pya.DText(text, pya.DTrans(pya.DVector(x, y)))
        top.shapes(ly.layer(METAL1, 25)).insert(shape)

    def place(cell, x, y):
        trans = pya.DTrans(pya.DVector(x, y))
        top.insert(pya.DCellInstArray(cell.cell_index(), trans))

    def resistor(x):
        """One rhigh; returns the centres of its lower and upper Metal1 pin."""
        params = {"w": "0.5u", "l": "5u", "b": "0", "Calculate": "R"}
        cell = ly.create_cell("rhigh", "SG13_dev", params)
        place(cell, x, 0)
        pins = pya.Region(cell.begin_shapes_rec(ly.layer(METAL1, 2))).merged()
        centres = [pin.bbox().center() for pin in pins.each()]
        return sorted(((c.x * 0.001 + x, c.y * 0.001) for c in centres), key=lambda c: c[1])

    def via(x, y, cell=top):
        box(METAL1, x - 0.2, y - 0.2, x + 0.2, y + 0.2, cell)
        box(VIA1, x - 0.095, y - 0.095, x + 0.095, y + 0.095, cell)
        box(METAL2, x - 0.2, y - 0.2, x + 0.2, y + 0.2, cell)

    inv = ly.create_cell(INV)
    inv.copy_tree(std.cell(INV))
    place(inv, 0, 0)
    (low1, up1), (low2, up2), (low3, up3) = resistor(-9.0), resistor(-6.0), resistor(-3.0)

    # n2: upper ends of R2 and R3
    y = up3[1] + 1
    for x, pin in (up2, up3):
        box(METAL1, x - 0.12, pin - 0.1, x + 0.12, y)
    box(METAL1, up2[0] - 0.12, y - 0.24, up3[0] + 0.12, y)
    # n1: lower ends of R1 and R2
    for x, pin in (low1, low2):
        box(METAL1, x - 0.12, -0.9, x + 0.12, pin + 0.1)
    box(METAL1, low1[0] - 0.12, -0.9, low2[0] + 0.12, -0.66)
    # R3 to VSS
    box(METAL1, low3[0] - 0.12, -0.9, low3[0] + 0.12, low3[1] + 0.1)
    box(METAL1, low3[0] - 0.12, -0.9, 0.3, -0.66)
    box(METAL1, 0, -0.9, 0.3, 0)
    # input of the inverter, and the tap
    box(METAL1, -1.14, 1.58, 0.6, 1.82)
    if kind.startswith("tap_right"):
        box(METAL1, up3[0], y - 0.24, -0.9, y)
        box(METAL1, -1.14, 1.58, -0.9, y)
    elif kind == "tap_wrong":
        x = low2[0]
        box(METAL1, x - 0.2, -1.8, x + 0.2, -0.8)
        via(x, -1.6)
        via(-1.0, 1.7)
        box(METAL2, x - 0.2, -1.8, -0.8, -1.4)
        box(METAL2, -1.2, -1.8, -0.8, 1.9)
    if kind == "tap_right_via_on_n1":
        cell = ly.create_cell("via_only")
        via(0, 0, cell)
        place(cell, (low1[0] + low2[0]) / 2, -0.78)

    label("P", *up1)
    label("Y", 2.4, 1.68)
    label("VDD", 1.925, 3.78)
    label("VSS", 1.405, 0)
    options = pya.SaveLayoutOptions()
    options.write_context_info = False
    options.gds2_write_timestamps = False
    ly.write(str(OUT / f"{kind}.gds"), options)


def main():
    libs = map(pya.Library.library_by_id, pya.Library.library_ids())
    lib = next(x for x in libs if x.name() == "SG13_dev")
    std = pya.Layout()
    std.read(str(PDK / "libs.ref/sg13g2_stdcell/gds/sg13g2_stdcell.gds"))
    for kind in ("tap_right", "tap_wrong", "tap_open", "tap_right_via_on_n1"):
        draw(kind, lib, std)


main()
