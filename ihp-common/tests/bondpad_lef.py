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

"""Check the bondpad LEF that the script of a PDK writes against its GDS.

Usage: klayout -zz -r bondpad_lef.py -rd pdk_dir=<PDK directory>
"""

import itertools
import os
import re
import subprocess
import tempfile

import pya

SCRIPT = os.path.join(pdk_dir, "libs.tech/klayout/tech/scripts/bondpad.py")  # noqa: F821
TECH = os.path.basename(os.path.normpath(pdk_dir)).removeprefix("ihp-")  # noqa: F821
LAYERS = {"Metal1": 8, "Metal2": 10, "Metal3": 30, "Metal4": 50, "TopMetal1": 126}
# A circle has a corner at each side, so a pin inside its metal ends just before the side
PIN_GAP = 250


def read_lef(path):
    """Return the macro size and the regions of the pin and of the blockages in dbu."""
    regions = {"PIN": {}, "OBS": {}}
    size = section = layer = None
    with open(path, encoding="utf-8") as file:
        for words in map(str.split, file):
            if not words:
                continue
            if words[0] in regions:
                section = words[0]
            elif words[0] == "SIZE":
                size = [round(float(words[index]) * 1000) for index in (1, 3)]
            elif words[0] == "LAYER":
                layer = regions[section].setdefault(words[1], pya.Region())
            elif words[0] == "RECT":
                layer.insert(pya.Box(*(round(float(word) * 1000) for word in words[1:5])))
    return size, regions["PIN"], regions["OBS"]


def check(work_dir, shape, diameter):
    """Return the differences between the LEF and the GDS of one bondpad."""
    gds, lef = f"{work_dir}/pad.gds", f"{work_dir}/pad.lef"
    subprocess.run(
        ["klayout", "-n", TECH, "-zz", "-r", SCRIPT, "-rd", f"diameter={diameter}",
         "-rd", f"shape={shape}", "-rd", f"output={gds}", "-rd", f"lef_output={lef}"],
        stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, check=False)
    if not os.path.exists(lef):
        return ["no LEF written"]
    size, pin, blocked = read_lef(lef)
    layout = pya.Layout()
    layout.read(gds)
    top = layout.top_cell()
    errors = []
    if top.bbox() != pya.Box(0, 0, *size):
        errors.append(f"GDS {top.bbox()} and LEF size {size} differ")
    if set(pin) != {"TopMetal1"}:
        errors.append(f"pin on {sorted(pin)}")
    elif not top.bbox().inside(pin["TopMetal1"].bbox().enlarged(PIN_GAP, PIN_GAP)):
        errors.append("pin ends before the sides of the pad")
    for name, number in LAYERS.items():
        metal = pya.Region(top.begin_shapes_rec(layout.layer(number, 0)))
        if not (pin.get(name, pya.Region()) - metal).is_empty():
            errors.append(f"pin outside {name}")
        if not (metal - blocked.get(name, pya.Region())).is_empty():
            errors.append(f"{name} not blocked")
    with open(lef, encoding="utf-8") as file:
        if not re.search(r"^ *CLASS COVER ;", file.read(), re.M):
            errors.append("class is not COVER")
    return errors


failed = 0
if "lef_output" not in open(SCRIPT, encoding="utf-8").read():
    print(f"{TECH}: bondpad.py writes no LEF, nothing to check")
else:
    shapes, diameters = ("square", "octagon", "circle"), ("40.0", "70.0", "80.0", "97.35")
    for case in itertools.product(shapes, diameters):
        with tempfile.TemporaryDirectory() as directory:
            found = check(directory, *case)
        failed += bool(found)
        print("FAIL" if found else "ok  ", *case, "; ".join(found))
pya.Application.instance().exit(1 if failed else 0)
