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

"""Compare the tap sizes in the CDL of the IO cells with the drawn ones.

Usage: tap_size.py <PDK directory> [--write]

Area and perimeter of every ptap1 come from the KLayout extraction in deep
mode. --write puts them into the CDL, without it the script lists the
differences. A cell that LVS compares flat (the clamps) adds its taps to the
pad cell. They are measured alone and taken off the pad cell again.
"""

import re
import sys
import tempfile
from concurrent.futures import ThreadPoolExecutor

from run_lvs import IMPLICIT, IO_DIR, TECH, lvs

CDL = f"{IO_DIR}/cdl/{TECH}_io.cdl"
TAP = re.compile(r"(?m)^(XR\d+ (\S+) \S+ [pn]tap1) A=(\S+) P(?:erim)?=(\S+)")
EXTRACTED = re.compile(r"(?m)^R\S+ (\S+) \S+ [pn]tap1 A=(\S+)p P=(\S+)u")
UNITS = {"n": 1e3, "u": 1, "p": 1, "f": 1e-3}


def subcircuits(netlist):
    """Return {name: text} of all subcircuits."""
    return {m[1]: m[0] for m in re.finditer(r"(?ms)^\.SUBCKT (\S+).*?^\.ENDS", netlist)}


def number(text):
    """Return a CDL size in um or um^2. A size without a unit is not valid."""
    return float(text[:-1]) * UNITS[text[-1]] if text[-1] in UNITS else 0.0


def extract(run_dir, cell, cdl):
    """Return {circuit: {net: [area, perimeter]}} for a cell and the cells it keeps."""
    lvs(run_dir, cell, cell, cdl, IMPLICIT)
    with open(f"{run_dir}/{cell}/{TECH}_io_extracted.cir", encoding="utf-8") as file:
        text = file.read().replace("\n+", "")
    sizes = {}
    for name, body in subcircuits(text).items():
        nets = sizes.setdefault(name, {})
        for net, area, perimeter in EXTRACTED.findall(body):
            total = nets.setdefault(net, [0, 0])
            total[0] += float(area)
            total[1] += float(perimeter)
    return sizes


def drawn_sizes(cdl, cells):
    """Return {(cell, net): [area, perimeter]} of the taps that belong to the cell itself."""
    joined = subcircuits(cdl.replace("\n+", ""))
    pins = {name: body.split("\n", 1)[0].split()[2:] for name, body in joined.items()}
    with tempfile.TemporaryDirectory() as run_dir, ThreadPoolExecutor(8) as pool:
        sizes = dict(zip(cells, pool.map(lambda cell: extract(run_dir, cell, cdl), cells)))
    drawn = {}
    for cell in cells:
        own = {net: list(size) for net, size in sizes[cell][cell].items()}
        for nets, child in re.findall(r"(?m)^X\S+ (.*) / (\S+)", joined[cell]):
            if child in sizes[cell] or child not in sizes:
                continue
            net_of = dict(zip(pins[child], nets.split()))
            for net, size in sizes[child][child].items():
                for i in (0, 1):
                    own[net_of[net]][i] -= size[i]
        drawn.update({(cell, net): size for net, size in own.items()})
    return drawn


def main():
    """List or correct the sizes and return the exit status."""
    with open(CDL, encoding="utf-8", newline="") as file:
        cdl = file.read()
    bodies = subcircuits(cdl)
    drawn = drawn_sizes(cdl, [name for name, body in bodies.items() if TAP.search(body)])
    wrong = 0
    for cell, body in bodies.items():
        def correct(match, cell=cell):
            nonlocal wrong
            size = drawn[cell, match[2]]
            if all(abs(number(old) / new - 1) < 1e-5 for old, new in zip(match.group(3, 4), size)):
                return match[0]
            wrong += 1
            new = f"A={size[0]:.7g}p P={size[1]:.7g}u"
            print(f"{cell} {match[2]}: A={match[3]} P={match[4]}, drawn {new}")
            return f"{match[1]} {new}"

        cdl = cdl.replace(body, TAP.sub(correct, body))
    print(f"{wrong} taps differ from the layout")
    if "--write" in sys.argv[2:]:
        with open(CDL, "w", encoding="utf-8", newline="") as file:
            file.write(cdl)
        return 0
    return 1 if wrong else 0


if __name__ == "__main__":
    sys.exit(main())
