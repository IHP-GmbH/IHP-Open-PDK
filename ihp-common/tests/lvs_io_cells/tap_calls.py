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
"""Check how KLayout LVS compares the tap calls "XR0 vss sub! ptap1 A=... P=..." of a CDL.

Usage: tap_calls.py <PDK directory>

Each cell has an NMOS and the tap. It is compared with a layout that has one tap of 1 x 2 um, and
with another netlist (SVS) in both orders, in flat and in deep mode. A call that the reader does
not support must stop the run on both sides, because a dropped call would match any layout. The
LVS database must have the sizes that the netlists give.
"""

import os
import re
import resource
import subprocess
import sys
import tempfile
from concurrent.futures import ThreadPoolExecutor

import gdstk

PDK_DIR = os.path.abspath(sys.argv[1])
LVS = f"{PDK_DIR}/libs.tech/klayout/tech/lvs/run_lvs.py"
NMOS = "M0 d g s sub! sg13_lv_nmos w=1u l=130n ng=1"
CALL = "XR0 vss sub! ptap1 "
TAP = CALL + "A=2p P=6u"
NINES = CALL + "A=9.99999p P=6u"
TAP_9_10 = f"{NINES}\nXR1 vss sub! ptap1 A=10p P=6u"
DEVICE = "R0 vss sub! ptap1 A={} P=6u"
OWN_TAP = """.SUBCKT ptap1 v b
M1 v v b b sg13_lv_nmos w={} l=130n ng=1
.ENDS
"""
EMPTY_TAP = ".SUBCKT ptap1 v b A=1p P=6u\n.ENDS\n"
MEMORY = 8 << 30  # bytes for each process
BLACK_BOX = ".SUBCKT box u v\n.ENDS\n"
CHILD = ".SUBCKT child v b ar=1p\nX0 v b ptap1 A={ar} P=6u\n.ENDS\n"
CHILD_NUMBER = ".SUBCKT child v b\nX0 v b ptap1 A=2p P=6u\n.ENDS\n"

# Expected result, tap in the netlist. Compared with the layout.
LAYOUT_CASES = [
    ("MATCH", TAP),
    ("MATCH", CALL + "R=100 A=2p P=6u"),
    ("MATCH", CALL + "A=2p P=6u R=100"),
    ("DIFFERENCE", ""),
    ("DIFFERENCE", CALL + "A=2p P=6.2u"),
    ("DIFFERENCE", CALL + "R=100 A=2.1p P=6u"),
    ("DIFFERENCE", f"{TAP}\nXR1 vss sub! ptap1 R=100 A=1p P=4u"),
    ("DIFFERENCE", f"{TAP}\nXR1 vss sub! ptap1 A=1p P=4u R=100"),
    ("STOP", TAP + " m=2"),
    ("STOP", CALL + "A={ar} P=6u"),
]

# Expected result, tap in both netlists, their areas in the database (um2) or None
NETLIST_CASES = [
    ("MATCH", TAP, TAP, ("2", "2")),
    ("MATCH", TAP, DEVICE.format("2p"), ("2", "2")),
    ("MATCH", TAP, CALL + "p = 6000n r=100 a=2000f m=1", ("2", "2")),
    ("MATCH", TAP, CALL + "P=6e-6 A=2e-12 m=1.0", ("2", "2")),
    ("DIFFERENCE", TAP, "", None),
    ("DIFFERENCE", TAP, CALL + "A=2p P=6.2u", None),
    ("DIFFERENCE", TAP, CALL + "A=3p P=6u", ("2", "3")),
    ("DIFFERENCE", TAP, DEVICE.format("3p"), ("2", "3")),
    ("DIFFERENCE", TAP, TAP.replace("ptap1", "ntap1"), None),
    ("DIFFERENCE", "", f"{CALL}R=100 A=1p P=4u", None),
    # close to each other: each side keeps its own value
    ("DIFFERENCE", TAP, CALL + "A=2.00001p P=6u", ("2", "2.00001")),
    ("MATCH", TAP, CALL + "A=2.0000001p P=6u", ("2", "2.0000001")),
    # two taps with the same six digits, and with six digits at a power of ten
    ("DIFFERENCE", TAP, f"{TAP}\nXR1 vss sub! ptap1 A=2.0000001p P=6u", ("2", "4.0000001")),
    ("MATCH", TAP_9_10, TAP_9_10, ("19.99999", "19.99999")),  # parallel taps are added
    ("MATCH", NINES, CALL + "A=10p P=6u", ("9.99999", "10")),  # inside of the tolerance
    ("MATCH", f"{TAP}\nXR1 vss sub! ptap1 A=2000f P=6000n", CALL + "A=4p P=12u", ("4", "4")),
    # multiplier, unknown or double parameter, third net, comment
    ("STOP", "", TAP + " m=2", None),
    ("STOP", TAP + " m=1", TAP + " m=2", None),
    ("STOP", DEVICE.format("2p"), TAP + " m=1.000001", None),
    ("STOP", TAP, TAP + " m=0", None),
    ("STOP", TAP, TAP + " m={foo}", None),
    ("STOP", "", TAP + " w=1u", None),
    ("STOP", DEVICE.format("2p"), CALL + "A=3p P=6u A=2p", None),
    ("STOP", DEVICE.format("2p"), TAP + " a=3p", None),
    ("STOP", "", "XR0 vss sub! vss ptap1 A=2p P=6u", None),
    ("STOP", DEVICE.format("2p"), TAP + " m=1.0000000000000001", None),
    ("STOP", DEVICE.format("2p"), TAP + " m=1000m", None),
    ("MATCH", DEVICE.format("2p"), TAP + " m=1e0", ("2", "2")),
    # comments, blanks and words that the reader would take for the model
    ("MATCH", TAP, TAP + " $ comment", ("2", "2")),
    ("MATCH", TAP, TAP + " ; comment m=2", ("2", "2")),
    ("MATCH", TAP, CALL + "A = 2p P = 6u $X=1 $Y=2", ("2", "2")),
    ("MATCH", TAP, "XR0 vss\n+ sub! ptap1 A =\n+ 2p P= 6u", ("2", "2")),
    ("STOP", "", CALL + "A = 2p P = 6u m=2 $ comment", None),
    ("DIFFERENCE", "", CALL + "A = 2p P = 6u $ comment", None),
    ("STOP", "", CALL + "A = 2p P = 6u m=2 foo", None),
    ("STOP", "", TAP + " foo", None),
    ("STOP", "", "XR0 vss sub! ptap1 foo A=2p P=6u", None),
    ("STOP", "", "XR0 vss $ sub! ptap1 A=2p P=6u foo", None),
    ("STOP", "", 'XR0 vss sub! "ptap1" A=2p P=6u', None),
    ("STOP", "", "XR0 vss sub! ptap1, A=2p P=6u", None),
    # the reader drops the last line, or hangs
    ("STOP", TAP, f"{TAP}\n* comment\n+ m=2", None),
    ("STOP", TAP, f"{TAP} $ comment\n+ m=2", None),
    ("STOP", "", "XR0 vss\n* comment\n+ sub! ptap1 A=2p P=6u", None),
    ("STOP", TAP, f"{TAP}\n\n+ m=2", None),
    ("STOP", TAP, CALL + "A= P=6u", None),
    ("STOP", "", CALL + "A=2p P= $ comment", None),
    ("STOP", TAP, CALL + "A=2pP=6u", None),
    ("STOP", TAP, CALL + "A=2p $X=1 / P=6u", None),
    ("STOP", TAP, CALL + "A=2p / P=6u", None),
    # parameters and formulas, also those that the reader knows
    ("STOP", DEVICE.format("0"), ("* title\n.param ar=3p\n", CALL + "A={ar} P=6u"), None),
    ("STOP", TAP, ("* title\n.param ar=2p\n", CALL + "A=ar P=6u"), None),
    ("STOP", TAP, ".param ar=2p\n" + CALL + "A={ar} P=6u", None),
    ("STOP", TAP, (CHILD, "X1 vss sub! child ar=2p"), None),
    ("STOP", TAP, CALL + "A={1p+1p} P=6u", None),
    ("STOP", TAP, TAP + " R={r}", None),
    ("STOP", DEVICE.format("0"), CALL + "A=0 P=6u", None),
    ("STOP", TAP, CALL + "A=bad P=6u", None),
    ("STOP", TAP, CALL + "A=2pF P=6u", None),
    # taps in a subcircuit, and a tap that the netlist defines itself
    ("MATCH", (CHILD_NUMBER, "X1 vss sub! child"), (CHILD_NUMBER, "X1 vss sub! child"), ("2", "2")),
    ("MATCH", (".SUBCKT ptap1 v b\n.ENDS\n", TAP), TAP, ("2", "2")),
    ("MATCH", (EMPTY_TAP, TAP), TAP, ("2", "2")),
    ("STOP", (EMPTY_TAP, CALL + "A=2p"), TAP, None),  # defaults are not used
    ("DIFFERENCE", CALL + "R=262.8 $ no size", TAP, None),
    ("DIFFERENCE", CALL + "R={ 1.0 / ( 1.0 / 3.0 ) } w=5.45u l=7.65u", TAP, None),  # from Xschem
    ("MATCH", CALL + "R={ 1.0 / ( 1.0 / 3.0 ) } w=5.45u l=7.65u", "", None),
    ("MATCH", (BLACK_BOX, "X1 ptap1 vss box W=1 ; ptap1"), (BLACK_BOX, "X1 ptap1 vss box W=1"),
     None),
    ("MATCH", (OWN_TAP.format("740n"), TAP + " m=2"), (OWN_TAP.format("740n"), TAP + " m=2"),
     None),
    ("DIFFERENCE", (OWN_TAP.format("740n"), TAP), (OWN_TAP.format("990n"), TAP), None),
    ("DIFFERENCE", (OWN_TAP.format("740n"), TAP), TAP, None),  # defined in one netlist only
    ("STOP", (BLACK_BOX, "X1 ptap1 vss box W=1 $ ptap1"), TAP, None),
]

# files next to the netlists, for the cases with .include and .lib
FILES = {
    "own 740.inc": OWN_TAP.format("740n"),
    "own 990.inc": OWN_TAP.format("990n"),
    "tap file.inc": TAP,
    "sections.lib": f".lib tt\n{TAP}\n.endl tt\n.lib ff\n{OWN_TAP.format('740n')}.endl ff\n",
    "models.lib": ".lib tt\n.lib 'more.lib' tt\n.endl\n.lib ff\n.param q=2\n.endl",
    "more.lib": ".lib tt\n.param q=1\n.endl\n.lib ff\n.lib 'models.lib' ff\n.endl",
}
NETLIST_CASES += [
    ("MATCH", TAP, '.include "tap file.inc"', ("2", "2")),
    ("DIFFERENCE", "", '.include "tap file.inc"', None),
    ("MATCH", ('.include "own 740.inc"\n', TAP), ('.include "own 740.inc"\n', TAP), None),
    ("DIFFERENCE", ('.include "own 740.inc"\n', TAP), ('.include "own 990.inc"\n', TAP), None),
    ("STOP", "", ".lib 'sections.lib' tt", None),
    ("MATCH", (".lib 'models.lib' tt\n", TAP), TAP, ("2", "2")),
]
# --global_nets=sub! joins the net of the cell with the top cell in the schematic only
JOINED = (".SUBCKT child v b\nM1 v v v b sg13_lv_nmos w=740n l=130n ng=1\n.ENDS\n",
          "X1 vss sub! child")
SPLIT = (".SUBCKT child v\nM1 v v v sub! sg13_lv_nmos w=740n l=130n ng=1\n.ENDS\n",
         "X1 vss child")
GLOBAL_CASES = [("MATCH", SPLIT, JOINED), ("DIFFERENCE", JOINED, SPLIT)]


def write_cdl(path, tap):
    """Write a cell with an NMOS and the given tap calls, with text in front of the cell."""
    before, calls = tap if isinstance(tap, tuple) else ("", tap)
    with open(path, "w", encoding="utf-8") as file:
        file.write(f"{before}.SUBCKT top vss\n{NMOS}\n{calls}\n.ENDS\n")
    return path


def write_layout(path):
    """Write a cell with an NMOS and one tap of 1 x 2 um."""
    library = gdstk.Library()
    top = library.new_cell("top")
    for layer, margin in ((1, 0), (14, 0.2), (40, 0), (8, 0)):  # Activ, pSD, Substrate, Metal1
        top.add(gdstk.rectangle((-margin, -margin), (1 + margin, 2 + margin), layer=layer))
    top.add(gdstk.rectangle((0.42, 0.92), (0.58, 1.08), layer=6))  # Cont
    top.add(gdstk.Label("sub!", (0.5, 1), layer=63))  # marks the device ptap1
    top.add(gdstk.rectangle((3, 0), (4, 1), layer=1))  # NMOS: Activ and GatPoly
    top.add(gdstk.rectangle((3.44, -0.3), (3.57, 1.3), layer=5))
    top.add(gdstk.Label("vss", (0.5, 1), layer=8, texttype=25))
    library.write_gds(path)
    return path


def lvs(run_dir, tap, other, mode, options):
    """Compare a netlist with a layout (None) or another netlist.

    Return the result and the tap areas in the database, schematic first.
    """
    os.makedirs(run_dir)
    for name, text in FILES.items():
        with open(f"{run_dir}/{name}", "w", encoding="utf-8") as file:
            file.write(text + "\n")
    netlist = write_cdl(f"{run_dir}/schematic.cdl", tap)
    if other is None:
        layout = "--layout=" + write_layout(f"{run_dir}/tap.gds")
    else:
        layout = "--layout_netlist=" + write_cdl(f"{run_dir}/layout.cdl", other)
    run = subprocess.run(
        [sys.executable, LVS, layout, f"--netlist={netlist}", "--topcell=top",
         f"--run_dir={run_dir}/run", f"--run_mode={mode}", *options],
        stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True, check=False)
    match = "Congratulations! Netlists match" in run.stdout
    if run.returncode:
        place = r"Tap call not supported: .* in \S+\.cdl, line \d+"
        stop = not match and re.search(place, run.stdout)
        return ("STOP" if stop else "ERROR"), ()
    areas = []
    for root, _, files in os.walk(f"{run_dir}/run"):
        for name in (name for name in files if name.endswith(".lvsdb")):
            with open(os.path.join(root, name), encoding="utf-8") as file:
                areas += re.findall(r"\bE\(A ([^ )]*)\)", file.read())
    areas = tuple(reversed(areas))  # the layout stands first
    if match:
        return "MATCH", areas
    return ("DIFFERENCE" if "Netlists don't match" in run.stdout else "ERROR"), areas


def main():
    """Run all checks and return the exit status."""
    # The netlist reader fills the memory at some of these calls if they are not stopped.
    hard = resource.getrlimit(resource.RLIMIT_AS)[1]
    memory = MEMORY if hard == resource.RLIM_INFINITY else min(MEMORY, hard)
    resource.setrlimit(resource.RLIMIT_AS, (memory, hard))
    jobs = [(expected, tap, None, None) for expected, tap in LAYOUT_CASES]
    for expected, tap, other, areas in NETLIST_CASES:
        jobs.append((expected, tap, other, areas))
        if tap != other:
            jobs.append((expected, other, tap, areas and areas[::-1]))
    jobs = [(*job, []) for job in jobs]
    jobs += [(*case, None, ["--global_nets=sub!"]) for case in GLOBAL_CASES]
    jobs = [(*job, mode) for job in jobs for mode in ("flat", "deep")]
    failed = 0
    with tempfile.TemporaryDirectory() as work_dir, \
            ThreadPoolExecutor(min(8, os.cpu_count() or 1)) as pool:
        runs = [pool.submit(lvs, f"{work_dir}/{index}", tap, other, mode, options)
                for index, (_, tap, other, _, options, mode) in enumerate(jobs)]
        for (expected, tap, other, areas, _, mode), run in zip(jobs, runs):
            result, found = run.result()
            good = expected == result and areas in (None, found)
            failed += not good
            against = "layout" if other is None else repr(other)
            print(f"{'ok  ' if good else 'FAIL'} {mode} {tap!r} against {against}: "
                  f"expected {expected} {areas or ''}, got {result} {found or ''}", flush=True)
    print(f"{len(jobs)} checks, {failed} failed")
    return 1 if failed else 0


if __name__ == "__main__":
    sys.exit(main())
