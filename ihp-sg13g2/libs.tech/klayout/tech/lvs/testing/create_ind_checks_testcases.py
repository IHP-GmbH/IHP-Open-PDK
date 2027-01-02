# =========================================================================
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
# =========================================================================

"""
Create the layouts of the inductor LVS checks (test-LVS-ind-checks).

One two-turn inductor and one inductor3 are cut out of the unit test
layouts of the PDK. Each is written as it is and with these changes:

    open       the vias at one end of one crossing are missing
    short      a bar on the winding metal shorts two turns
    cross      a bar on the metal of the crossings shorts two turns, with its vias
    strap      a bar on the first metal below the coil shorts two turns, with its vias

The inductor also has these cases:

    wrong      the winding is drawn on the metal of the crossings
    outside    as strap, but the two turns are only joined outside the marker
    bypass     open, and a bar below the coil joins the two arcs elsewhere
    double     open at the crossing between the arcs, and a bar on the metal of
               the crossings joins both leads
    reinforce  a bar below the coil runs along one lead, with vias at both ends (legal)
    ring       a ring below the coil is connected once to one lead (legal)
    pad        a pad on the winding metal lies inside the turns (legal)
    wire       a wire on the winding metal meets the port LA, whose lead is on the
               metal of the crossings
    wires      the same, and a second wire on the metal of the crossings meets it too
    under      the winding metal goes from a turn into the port LA, without a via and
               not up to the marker edge (legal)
    flare      the same, and the lead LA is wider than the port at the marker edge (legal)
    under_open, flare_open
               the same two, and the lead LA is cut
    parallel   a second strip on the metal of the crossings, with its own vias, runs
               beside the crossing between the arcs (legal, but a closed loop)
    single     a single-ended coil: the port LB is not connected to anything (legal)
    edge       a ring on the winding metal runs along the marker edge over both ports

The inductor3 also has these cases:

    over       the winding metal goes from LC over the port LA, without a via (legal)
    over_open  the same, and the lead LA is cut
    tap_open   the metal of the crossings goes from LA over the port LC, without a
               via, and the lead LC is cut

A single-turn inductor is written as it is and with one change:

    ground     a single-ended coil: the port LB is tied to a substrate tap (legal)

Usage, the second call is for SG13CMOS5L:
    python3 create_ind_checks_testcases.py
    python3 create_ind_checks_testcases.py --stack 126 125 50 49 30 29 10 --pdk-dir <ihp-sg13cmos5l>
"""

import argparse
import os

import klayout.db as kdb

HERE = os.path.dirname(os.path.abspath(__file__))
TESTING = os.path.join("libs.tech", "klayout", "tech", "lvs", "testing", "testcases")

# Vias and metals from the top metal of SG13G2 down to Metal1
STACK = [134, 133, 126, 125, 67, 66, 50, 49, 30, 29, 10, 19, 8]

# These cases have a netlist of their own, so the cell has the name of the case
OWN_NETLIST = ("_single", "_ground")

# Cell name, unit test layout, number of pins
COILS = [("ind1", "inductor", 2), ("ind2", "inductor", 2), ("ind3", "inductor3", 3)]


def cut_coil(src, pins, crossings=True):
    """Return a layout with the smallest coil of src that has this number of pins.

    With crossings it is a two-turn coil, without them a single turn.
    """
    top = src.top_cell()
    region = {i: kdb.Region(top.begin_shapes_rec(i)).merged() for i in src.layer_indexes()}
    marker, pin = region[src.layer(27, 0)], region[src.layer(27, 2)]
    vias = region[src.layer(args.stack[1], 0)]
    found = [m for m in marker.each()
             if (pin & kdb.Region(m)).count() == pins and (vias & kdb.Region(m)).is_empty() != crossings]
    box = min(found, key=lambda m: m.area()).bbox().enlarged(1000, 1000)
    dst = kdb.Layout()
    dst.dbu = src.dbu
    cell = dst.create_cell("COIL")
    for i, reg in region.items():
        shapes = cell.shapes(dst.layer(src.get_info(i)))
        shapes.insert(reg & kdb.Region(box))
        shapes.insert(kdb.Texts(top.begin_shapes_rec_touching(i, box)))
    return dst


def remove_vias(layout, end=min):
    """Remove the vias at the lowest end of a crossing, or with max at the highest."""
    cell = layout.top_cell()
    shapes = cell.shapes(layout.layer(args.stack[1], 0))
    vias = kdb.Region(shapes)
    group = end(vias.sized(1500).merged().each(), key=lambda p: (p.bbox().bottom, p.bbox().left))
    shapes.clear()
    shapes.insert(vias.outside(kdb.Region(group)))


def metal_and_via_shapes(layout):
    """Return the shapes of the metals from the winding down and of the vias between them."""
    shapes = [layout.top_cell().shapes(layout.layer(number, 0)) for number in args.stack]
    return shapes[::2], shapes[1::2]


def connect_down(layout, x, y, first, last):
    """Connect metal number first to metal number last, counted from the winding down."""
    metals, vias = metal_and_via_shapes(layout)
    for i in range(first, last):
        vias[i].insert(kdb.Box(x - 250, y - 250, x + 250, y + 250))
        metals[i + 1].insert(kdb.Box(x - 900, y - 900, x + 900, y + 900))


def bridge_turns(layout, level):
    """Short two turns on the metal with this number, counted from the winding down."""
    metals, _ = metal_and_via_shapes(layout)
    gap = next(pair for pair in kdb.Region(metals[0]).merged().space_check(5000).each()
               if pair.first.d().x == 0 and min(pair.first.length(), pair.second.length()) > 5000)
    left, right = sorted((gap.first.p1.x, gap.second.p1.x))
    y = gap.first.bbox().center().y
    if level:
        left, right = left - 1000, right + 1000
        connect_down(layout, left, y, 0, level)
        connect_down(layout, right, y, 0, level)
    metals[level].insert(kdb.Box(left, y - 900, right, y + 900))


def strap(layout):
    bridge_turns(layout, level=len(args.stack) // 2)


def bypass(layout):
    """Open the crossing between two arcs and join the two arcs it connected by a bar below the coil."""
    remove_vias(layout, max)
    metals, _ = metal_and_via_shapes(layout)
    for x in 414000, 418100:
        connect_down(layout, x, 51000, 0, len(metals) - 1)
    metals[-1].insert(kdb.Box(414000, 50100, 418100, 51900))


def double_fault(layout):
    """Open the crossing between two arcs and short both leads, which are on the metal of the crossings."""
    remove_vias(layout, max)
    metals, _ = metal_and_via_shapes(layout)
    metals[1].insert(kdb.Box(397000, 11000, 403000, 13000))


def parallel_crossing(layout):
    """Connect the two arcs by a second strip on the metal of the crossings."""
    metals, _ = metal_and_via_shapes(layout)
    for x in 384160, 410230:
        connect_down(layout, x, 61500, 0, 1)
    metals[1].insert(kdb.Box(384160, 60600, 410230, 62400))


def ground(layout):
    """Lead the port LB out of the marker and down to a substrate tap."""
    cell = layout.top_cell()
    lead = port(layout, 1)
    x, y = lead.center().x, lead.bottom - 8000
    down = STACK[STACK.index(args.stack[0]):]
    # SG13CMOS5L has no Metal5 and no Via4
    down = [layer for layer in down if args.stack[0] == STACK[0] or layer not in (67, 66)]
    cell.shapes(layout.layer(down[0], 0)).insert(kdb.Box(lead.left, y - 900, lead.right, lead.bottom))
    for via, metal in zip(down[1::2], down[2::2]):
        cell.shapes(layout.layer(via, 0)).insert(kdb.Box(x - 250, y - 250, x + 250, y + 250))
        cell.shapes(layout.layer(metal, 0)).insert(kdb.Box(x - 900, y - 900, x + 900, y + 900))
    # Contact, active area and pSD of the tap
    for layer, half in (6, 80), (1, 900), (14, 1200):
        cell.shapes(layout.layer(layer, 0)).insert(kdb.Box(x - half, y - half, x + half, y + half))


def join_outside(layout):
    """Lead two turns out of the marker below the coil and join them there."""
    metals, _ = metal_and_via_shapes(layout)
    end = layout.top_cell().bbox().right + 5000
    for x, y in (414000, 49000), (418100, 55000):
        connect_down(layout, x, y, 0, len(metals) - 1)
        metals[-1].insert(kdb.Box(x, y - 900, end, y + 900))
    metals[-1].insert(kdb.Box(end - 1800, 49000, end, 55000))


def reinforce_lead(layout):
    """Put a bar below the coil beside the lead LA, which is on the metal of the crossings."""
    metals, _ = metal_and_via_shapes(layout)
    for y in 9000, 18000:
        connect_down(layout, 397950, y, 1, len(metals) - 1)
        metals[-1].insert(kdb.Box(393000, y - 900, 397950, y + 900))
    metals[-1].insert(kdb.Box(393000, 9000, 394800, 18000))


def add_ring(layout):
    """Connect a closed ring below the coil to the lead LA at one place."""
    metals, _ = metal_and_via_shapes(layout)
    connect_down(layout, 397950, 9000, 1, len(metals) - 1)
    ring = kdb.Region(kdb.Box(388000, 8100, 398850, 21000)) - kdb.Region(kdb.Box(389800, 9900, 397050, 19200))
    metals[-1].insert(ring)


def add_pad(layout):
    metals, _ = metal_and_via_shapes(layout)
    metals[0].insert(kdb.Box(393000, 45000, 407000, 59000))


def port(layout, number):
    """Return the box of a port, counted from the left: LA, LC and LB, or LA and LB."""
    pins = kdb.Region(layout.top_cell().shapes(layout.layer(27, 2))).merged()
    return sorted((pin.bbox() for pin in pins.each()), key=lambda box: box.left)[number]


def cut_lead(shapes, box):
    """Cut the lead above this port."""
    rest = kdb.Region(shapes) - kdb.Region(kdb.Box(box.left, box.top + 3000, box.right, box.top + 5000))
    shapes.clear()
    shapes.insert(rest)


def wire(layout, last):
    """Lead wires on the winding metal and the metals down to last to the port LA."""
    metals, _ = metal_and_via_shapes(layout)
    lead = port(layout, 0)
    for metal in metals[:last + 1]:
        metal.insert(kdb.Box(lead.left, lead.bottom - 900, lead.right, lead.bottom))


def cover_port(layout, metal):
    """Draw a bar on this metal over the upper end of the ports LA and LC."""
    metals, _ = metal_and_via_shapes(layout)
    lead, tap = port(layout, 0), port(layout, 1)
    metals[metal].insert(kdb.Box(lead.left, lead.top - 100, tap.right, lead.top + 1900))
    return metals, lead, tap


def under(layout, flare=False, cut=False):
    """Draw winding metal from the turn above the port LA down into it."""
    metals, _ = metal_and_via_shapes(layout)
    lead = port(layout, 0)
    metals[0].insert(kdb.Box(lead.left, lead.top - 100, lead.right, lead.bottom + 34000))
    if flare:
        metals[1].insert(kdb.Box(lead.left - 100, lead.bottom, lead.right + 100, lead.top + 500))
    if cut:
        cut_lead(metals[1], lead)


def add_edge_ring(layout):
    metals, _ = metal_and_via_shapes(layout)
    marker = kdb.Region(layout.top_cell().shapes(layout.layer(27, 0))).merged()
    metals[0].insert(marker - marker.sized(-1500))


def over_open(layout):
    metals, lead, _ = cover_port(layout, 0)
    cut_lead(metals[1], lead)


def tap_open(layout):
    metals, _, tap = cover_port(layout, 1)
    cut_lead(metals[0], tap)


def move_winding(layout):
    """Draw the winding on the metal of the crossings."""
    wind, _, cross = (layout.top_cell().shapes(layout.layer(n, 0)) for n in args.stack[:3])
    cross.insert(wind)
    wind.clear()


SINGLE_TURN_CASES = {
    "": lambda layout: None,
    "_ground": ground,
}
CASES = {
    "": lambda layout: None,
    "_open": remove_vias,
    "_short": lambda layout: bridge_turns(layout, level=0),
    "_cross": lambda layout: bridge_turns(layout, level=1),
    "_strap": strap,
}
INDUCTOR_CASES = {
    "_wrong": move_winding,
    "_outside": join_outside,
    "_bypass": bypass,
    "_double": double_fault,
    "_reinforce": reinforce_lead,
    "_ring": add_ring,
    "_pad": add_pad,
    "_wire": lambda layout: wire(layout, last=0),
    "_wires": lambda layout: wire(layout, last=1),
    "_under": under,
    "_under_open": lambda layout: under(layout, cut=True),
    "_flare": lambda layout: under(layout, flare=True),
    "_flare_open": lambda layout: under(layout, flare=True, cut=True),
    "_parallel": parallel_crossing,
    "_single": lambda layout: None,
    "_edge": add_edge_ring,
}
INDUCTOR3_CASES = {
    "_over": lambda layout: cover_port(layout, metal=0),
    "_over_open": over_open,
    "_tap_open": tap_open,
}


def main():
    layouts = os.path.join(args.pdk_dir, TESTING, "unit", "ind_devices", "layout")
    out_dir = os.path.join(args.pdk_dir, TESTING, "manual_tests", "ind_checks")
    cases = {"ind1": SINGLE_TURN_CASES, "ind2": {**CASES, **INDUCTOR_CASES}, "ind3": {**CASES, **INDUCTOR3_CASES}}
    for name, unit, pins in COILS:
        for suffix, draw in cases[name].items():
            src = kdb.Layout()
            src.read(os.path.join(layouts, f"{unit}.gds"))
            dst = cut_coil(src, pins, crossings=name != "ind1")
            draw(dst)
            dst.rename_cell(dst.top_cell().cell_index(), name + suffix * (suffix in OWN_NETLIST))
            options = kdb.SaveLayoutOptions()
            options.gds2_write_timestamps = False
            dst.write(os.path.join(out_dir, f"{name}{suffix}.gds"), options)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(
        description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--pdk-dir", default=os.path.join(HERE, *[".."] * 5))
    parser.add_argument("--stack", type=int, nargs="+", default=[134, 133, 126, 125, 67],
                        help="GDS layers from the winding metal to the first metal below the coil, "
                             "with the vias")
    args = parser.parse_args()
    main()
