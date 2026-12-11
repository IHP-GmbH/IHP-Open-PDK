#!/usr/bin/env python3

########################################################################
#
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
#
########################################################################

"""Check that the views of the IO library of a PDK agree on cells and pins.

Usage: io_views_test.py <pdk_dir>, e.g. io_views_test.py ihp-sg13g2

Every LEF macro must exist in every LEF file, all Liberty files, the Verilog, SPICE and CDL netlists, the
cell list, the GDS and as Xschem symbol and schematic. Per cell, the pins of every LEF file, Verilog,
Liberty and SPICE must be the same set, and the CDL ports the same as the SPICE ports, apart from `padbare`
of IOPadAnalog, which the CDL leaves out on purpose (see the IO README). Every SPICE subcircuit must exist
in the GDS. Every Xschem symbol and schematic must list its pins in the port order of the SPICE netlist, so
that a netlist that takes the subcircuits from the PDK SPICE is wired correctly.
"""

import re
import struct
import sys
from pathlib import Path

CDL_ONLY_MISSING = {"IOPadAnalog": {"padbare"}}
PIN_INSTANCE = re.compile(r"^C \{(?:devices/)?(?:ipin|opin|iopin)\.sym\} .*?\blab=([^\s}]+)", re.M)


def lef_pins(text):
    return {m.group(1): re.findall(r"^  PIN (\S+)", m.group(2), re.M)
            for m in re.finditer(r"^MACRO (\S+)\n(.*?)^END \1\b", text, re.M | re.S)}


def liberty_pins(text):
    """Pins (signal and pg) of every cell group of a Liberty file."""
    out = {}
    for m in re.finditer(r"^\s*cell ?\(\s*\"?(\w+)\"?\s*\)\s*\{", text, re.M):
        i, depth = text.index("{", m.start()), 0
        j = i
        while True:
            depth += {"{": 1, "}": -1}.get(text[j], 0)
            j += 1
            if depth == 0:
                break
        body = text[i:j]
        out[m.group(1)] = set(re.findall(r"\b(?:pg_)?pin ?\(\s*\"?(\w+)\"?\s*\)", body))
    return out


def verilog_ports(text):
    return {m.group(1): [p.strip() for p in m.group(2).split(",") if p.strip()]
            for m in re.finditer(r"^module (\S+)\s*\(([^)]*)\)\s*;", text, re.M)}


def subckt_ports(text):
    return {m.group(1): [t for t in m.group(2).split() if "=" not in t]
            for m in re.finditer(r"^\.subckt\s+(\S+)\s+(.*)$", text, re.M | re.I)}


def symbol_pins(text):
    """Pin names of an Xschem symbol in file order, a repeated name (a supply drawn twice) counted once."""
    names = []
    for m in re.finditer(r"^B 5 .*?\bname=([^\s}]+)", text, re.M):
        if m.group(1) not in names:
            names.append(m.group(1))
    return names


def gds_structures(path):
    """Names of all structures of a GDS file (STRNAME records), read record by record."""
    names = set()
    with open(path, "rb") as fh:
        data = fh.read()
    i = 0
    while i + 4 <= len(data):
        n, rtype = struct.unpack(">HB", data[i:i + 3])
        if n < 4:
            break
        if rtype == 0x06:
            names.add(data[i + 4:i + n].rstrip(b"\0").decode("ascii"))
        i += n
    return names


def check_lef_files(lef, main_lef, prefix, err):
    """Every LEF file has the macros of the main LEF, each with the same pins."""
    for name, macros in lef.items():
        if set(macros) != set(main_lef):
            err(f"{name}: macros differ from {prefix}_io.lef: {sorted(set(macros) ^ set(main_lef))}")
        for cell in sorted(set(macros) & set(main_lef)):
            if set(macros[cell]) != set(main_lef[cell]):
                err(f"{cell}: pins in {name} {sorted(macros[cell])} != {prefix}_io.lef {sorted(main_lef[cell])}")


def check_cell(cell, pins, views, err):
    """One LEF macro against the Liberty, Verilog, SPICE and CDL views, the cell list, the GDS and Xschem."""
    short = cell.split("_", 1)[1]
    ref = set(pins)
    for name, cells in views["libs"].items():
        # the corner libraries list every pin, the dummy library only the signal pins
        if cell not in cells:
            err(f"{cell}: missing in {name}")
        elif "dummy" in name and not cells[cell] <= ref:
            err(f"{cell}: {name} pins {sorted(cells[cell] - ref)} not in LEF")
        elif "dummy" not in name and cells[cell] != ref:
            err(f"{cell}: {name} pins {sorted(cells[cell])} != LEF {sorted(ref)}")
    for view in ("Verilog", "SPICE"):
        ports = views[view]
        if cell not in ports:
            err(f"{cell}: missing in {view}")
        elif set(ports[cell]) != ref:
            err(f"{cell}: {view} ports {sorted(ports[cell])} != LEF {sorted(ref)}")
    spice, cdl = views["SPICE"], views["CDL"]
    if cell in spice:
        want = [p for p in spice[cell] if p not in CDL_ONLY_MISSING.get(short, set())]
        if cell not in cdl:
            err(f"{cell}: missing in CDL")
        elif cdl[cell] != want:
            err(f"{cell}: CDL ports {cdl[cell]} != SPICE without the documented exceptions {want}")
    if cell not in views["celllist"]:
        err(f"{cell}: missing in the cell list")
    if cell not in views["gds"]:
        err(f"{cell}: missing in the GDS")
    for d, kind in ((views["sym_dir"], "sym"), (views["sch_dir"], "sch")):
        if not (d / f"{cell}.{kind}").is_file():
            err(f"{cell}: no Xschem {kind}")


def check_xschem_order(sym_dir, sch_dir, spice, err):
    """Pin order of every Xschem symbol and schematic, subcells included."""
    for f in sorted(sym_dir.glob("*.sym")):
        if f.stem in spice and symbol_pins(f.read_text(encoding="utf-8")) != spice[f.stem]:
            err(f"{f.stem}.sym: pins {symbol_pins(f.read_text(encoding='utf-8'))} not in SPICE order {spice[f.stem]}")
    for f in sorted(sch_dir.glob("*.sch")):
        order = PIN_INSTANCE.findall(f.read_text(encoding="utf-8"))
        if f.stem in spice and order != spice[f.stem]:
            err(f"{f.stem}.sch: pins {order} not in SPICE order {spice[f.stem]}")


def main():
    if len(sys.argv) != 2:
        print(__doc__)
        return 2
    pdk_dir = Path(sys.argv[1])
    prefix = pdk_dir.name.replace("ihp-", "")
    lib = pdk_dir / "libs.ref" / f"{prefix}_io"
    if not lib.is_dir():
        print(f"{pdk_dir.name}: no IO library, nothing to check")
        return 0
    errors = []
    err = errors.append

    lef = {f.name: lef_pins(f.read_text(encoding="utf-8")) for f in sorted((lib / "lef").glob("*.lef"))}
    main_lef = lef.get(f"{prefix}_io.lef")
    if not main_lef:
        print(f"ERROR: {lib}/lef/{prefix}_io.lef missing or without macros\nFAILED")
        return 1
    check_lef_files(lef, main_lef, prefix, err)
    libs = {f.name: liberty_pins(f.read_text(encoding="utf-8")) for f in sorted((lib / "lib").glob("*.lib"))}
    if not libs:
        err(f"no Liberty file in {lib}/lib")
    views = {
        "libs": libs,
        "Verilog": verilog_ports((lib / "verilog" / f"{prefix}_io.v").read_text(encoding="utf-8")),
        "SPICE": subckt_ports((lib / "spice" / f"{prefix}_io.spice").read_text(encoding="utf-8")),
        "CDL": subckt_ports((lib / "cdl" / f"{prefix}_io.cdl").read_text(encoding="utf-8")),
        "celllist": set((lib / "doc" / f"{prefix}_io.celllist").read_text(encoding="utf-8").split()),
        "gds": gds_structures(lib / "gds" / f"{prefix}_io.gds"),
        "sym_dir": lib / "sym" / "xschem",
        "sch_dir": lib / "sch" / "xschem",
    }
    spice = views["SPICE"]
    for cell in sorted(views["celllist"] - set(spice)):
        err(f"{cell}: in the cell list, but no SPICE subcircuit")
    for cell in sorted(set(spice) - views["gds"]):
        err(f"{cell}: SPICE subcircuit without GDS structure")

    for cell, pins in sorted(main_lef.items()):
        check_cell(cell, pins, views, err)
    check_xschem_order(views["sym_dir"], views["sch_dir"], spice, err)

    n_sym = len(list(views["sym_dir"].glob("*.sym")))
    print(f"{pdk_dir.name}: {len(main_lef)} IO cells in {len(lef)} LEF, {len(libs)} Liberty, Verilog, SPICE, CDL, "
          f"cell list and GDS ({len(views['gds'])} structures); {n_sym} Xschem symbols")
    for e in errors:
        print("ERROR:", e)
    print("FAILED" if errors else "PASSED")
    return 1 if errors else 0


if __name__ == "__main__":
    sys.exit(main())
