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

"""Generate the power-cut cells of an IO library from its fillers, in every view.

Usage: io_powercuts.py [--check] [--widths W ...] <pdk_dir>, e.g. io_powercuts.py ihp-sg13g2

A power cut is the IO filler of the same width with the cut supplies removed on every layer:
  <prefix>_PowercutVdd<w>    cuts vdd
  <prefix>_PowercutIOVdd<w>  cuts iovdd
  <prefix>_Powercut<w>       cuts vdd and iovdd
vss and iovss are never cut. The GDS cells come from a net extraction of the filler: every shape on a cut
net goes, rails, vias, contacts, N-well taps and N-wells, with their pin shapes (<metal>/2) and labels
(<metal>/25). The two N-well strips that run through the ring at y = 147.73..149.27 um and 166.23..167.77 um
have no label in a filler. Inside the pads they belong to iovdd and vdd, so they go with those supplies.
Every other shape, the `sub!` labels of the ptap1 devices included, is copied unchanged.

Without --check the script writes the library in place: it removes power cuts that are already there and adds
the new ones to the GDS (appended before ENDLIB, all other bytes unchanged), the LEF, Liberty, Verilog, SPICE
and CDL files (each cut a copy of its filler without the cut supplies, after the last filler), the Xschem
symbols and schematics (the note of a cut schematic is the filler's, with the cut named and the cut supplies
no longer passing through) and the cell list. With --check it does the same in a temporary copy and fails when a
file differs from the library, so a regeneration of the fillers that leaves the cuts stale is caught.

The default widths are 1000, 2000, 4000 and 10000 (5 to 50 um). Narrower cuts leave the N-wells of the
neighbour cells, on different nets after the cut, closer than rule NW.b1 (1.8 um) allows.
Needs the KLayout Python module (klayout.db).
"""

import argparse
import filecmp
import re
import shutil
import struct
import sys
import tempfile
from pathlib import Path

import klayout.db as kdb

FAMILIES = [("Powercut", ("vdd", "iovdd")), ("PowercutIOVdd", ("iovdd",)), ("PowercutVdd", ("vdd",))]
WIDTHS = [1000, 2000, 4000, 10000]
STRIPS = [((147.73, 149.27), "iovdd"), ((166.23, 167.77), "vdd")]
IOVDD_FEOL = (5.0, 62.0)  # iovdd N-well and Metal1 bands, unlabelled in older Filler200 versions

LAYERS = {"Activ": (1, 0), "GatPoly": (5, 0), "NWell": (31, 0), "pSD": (14, 0), "Cont": (6, 0),
          "Metal1": (8, 0), "Via1": (19, 0), "Metal2": (10, 0), "Via2": (29, 0), "Metal3": (30, 0),
          "Via3": (49, 0), "Metal4": (50, 0), "Via4": (66, 0), "Metal5": (67, 0), "TopVia1": (125, 0),
          "TopMetal1": (126, 0), "TopVia2": (133, 0), "TopMetal2": (134, 0)}
STACK_SG13G2 = ["Metal1", "Via1", "Metal2", "Via2", "Metal3", "Via3", "Metal4", "Via4", "Metal5", "TopVia1",
                "TopMetal1", "TopVia2", "TopMetal2"]
STACK_SG13CMOS5L = ["Metal1", "Via1", "Metal2", "Via2", "Metal3", "Via3", "Metal4", "TopVia1", "TopMetal1"]
TEXTS = {"Metal1": (8, 25), "Metal2": (10, 25), "Metal3": (30, 25), "Metal4": (50, 25), "Metal5": (67, 25),
         "TopMetal1": (126, 25), "TopMetal2": (134, 25)}
METALS = [(layer, 0) for layer, _ in TEXTS.values()]


# --- GDS: extraction and cut cells --------------------------------------------------------------------------

def extract(layout, cell, stack):
    """Flat net extraction of a filler. Returns (l2n, {layer name: region})."""
    l2n = kdb.LayoutToNetlist(kdb.RecursiveShapeIterator(layout, cell, []))
    reg = {}
    for name, (layer, dt) in LAYERS.items():
        reg[name] = l2n.make_polygon_layer(layout.layer(layer, dt), name)
    txt = {name: l2n.make_text_layer(layout.layer(layer, dt), name + "_lbl") for name, (layer, dt) in TEXTS.items()}
    diff = reg["Activ"] - reg["GatPoly"]
    ntap = (diff & reg["NWell"]) - reg["pSD"]
    ptap = diff & reg["pSD"]
    l2n.register(ntap, "ntap")
    l2n.register(ptap, "ptap")
    for r in (ntap, ptap, reg["NWell"], reg["Cont"]):
        l2n.connect(r)
    l2n.connect(ntap, reg["NWell"])
    l2n.connect(ntap, reg["Cont"])
    l2n.connect(ptap, reg["Cont"])
    l2n.connect(reg["Cont"], reg["Metal1"])
    for name in stack:
        l2n.connect(reg[name])
    for a, b in zip(stack, stack[1:]):
        l2n.connect(reg[a], reg[b])
    for name in TEXTS:
        l2n.connect(reg[name], txt[name])
    l2n.extract_netlist()
    return l2n, dict(reg, ntap=ntap, ptap=ptap)


def net_names(l2n, reg, circuit, dbu):
    """Name of every net; unlabelled nets get the supply they join in the pads."""
    out = {}
    for net in circuit.each_net():
        name = net.expanded_name()
        if name.startswith("$"):
            nwell = l2n.shapes_of_net(net, reg["NWell"], True)
            if not nwell.is_empty():
                b = nwell.bbox().to_dtype(dbu)
                for (y0, y1), supply in STRIPS:
                    if abs(b.bottom - y0) < 0.01 and abs(b.top - y1) < 0.01:
                        name = supply
            if name.startswith("$"):
                feol = kdb.Region()
                for lname in ("NWell", "ntap", "Cont", "Metal1"):
                    feol.insert(l2n.shapes_of_net(net, reg[lname], True))
                if not feol.is_empty():
                    b = feol.bbox().to_dtype(dbu)
                    if b.bottom >= IOVDD_FEOL[0] and b.top <= IOVDD_FEOL[1]:
                        name = "iovdd"
        out[net] = name
    return out


def cut_regions(layout, cell, cut, stack):
    """Per GDS layer, the region of all shapes on nets that are cut."""
    l2n, reg = extract(layout, cell, stack)
    circuit = next(l2n.netlist().each_circuit_top_down())
    out = {}
    for net, name in net_names(l2n, reg, circuit, layout.dbu).items():
        if name not in cut:
            continue
        for lname, r in reg.items():
            key = LAYERS["Activ"] if lname in ("ntap", "ptap") else LAYERS.get(lname)
            shapes = l2n.shapes_of_net(net, r, True)
            if key and not shapes.is_empty():
                out.setdefault(key, kdb.Region()).insert(shapes)
    return {key: r.merged() for key, r in out.items()}


def polygon_key(p):
    b = p.bbox()
    return (b.left, b.bottom, b.right, b.top, p.area(), p.num_points())


def make_cut(layout, src, name, cut, stack, out):
    """Copy src into a new cell of out without the shapes of the cut nets. Returns partly cut shapes."""
    cuts = cut_regions(layout, src, cut, stack)
    dst = out.create_cell(name)
    partial = []
    for li in layout.layer_indexes():
        info = layout.get_info(li)
        key = (info.layer, info.datatype)
        oli = out.layer(info.layer, info.datatype)
        region = cuts.get(key)
        if region is None and key[1] == 2 and (key[0], 0) in METALS:
            region = cuts.get((key[0], 0))
        tregion = cuts.get((key[0], 0)) if key[1] == 25 and (key[0], 0) in METALS else None
        drop = set()
        if region is not None:
            orig = kdb.Region(src.shapes(li))
            orig.merged_semantics = False
            drop = {polygon_key(p) for p in orig.inside(region).each()}
            partial += [(key, p.bbox().to_dtype(layout.dbu)) for p in orig.interacting(region).each()
                        if polygon_key(p) not in drop]
        for s in src.shapes(li).each():
            if s.is_text():
                at = kdb.Region(kdb.Box(s.text.x - 1, s.text.y - 1, s.text.x + 1, s.text.y + 1))
                if tregion is not None and not at.interacting(tregion).is_empty():
                    continue
            elif drop and polygon_key(s.polygon) in drop:
                continue
            dst.shapes(oli).insert(s)
    return partial


def gds_records(data):
    i = 0
    while i + 4 <= len(data):
        n, rtype = struct.unpack(">HB", data[i:i + 3])
        if n < 4:
            return
        yield rtype, i, n
        i += n


def gds_strip(data, pattern):
    """Remove the structures whose name matches pattern."""
    out, keep, start = bytearray(), True, 0
    for rtype, i, n in gds_records(data):
        if rtype == 0x05:  # BGNSTR
            out += data[start:i]
            start, keep = i, True
        elif rtype == 0x06 and re.fullmatch(pattern, data[i + 4:i + n].rstrip(b"\0").decode("ascii")):
            keep = False
        elif rtype == 0x07:  # ENDSTR
            if keep:
                out += data[start:i + n]
            start = i + n
    return bytes(out + data[start:])


def gds_append(base, extra):
    """base with the structures of extra appended before its ENDLIB, padding kept to the block size of base."""
    rb, re_ = list(gds_records(base)), list(gds_records(extra))
    units = [base[i:i + n] for t, i, n in rb if t == 0x03], [extra[i:i + n] for t, i, n in re_ if t == 0x03]
    if units[0] != units[1]:
        sys.exit("GDS UNITS differ")
    end_b = next(i for t, i, n in rb if t == 0x04)
    first = next(i for t, i, n in re_ if t == 0x05)
    end_e = next(i for t, i, n in re_ if t == 0x04)
    out = base[:end_b] + extra[first:end_e] + base[end_b:end_b + 4]
    if len(base) > end_b + 4:  # base ends in zero padding: pad to a 2048-byte block again
        out += b"\0" * (-len(out) % 2048)
    return out


def write_gds(gds, prefix, widths):
    layout = kdb.Layout()
    layout.read(str(gds))
    stack = STACK_SG13CMOS5L if prefix == "sg13cmos5l" else STACK_SG13G2
    out = kdb.Layout()
    out.dbu = layout.dbu
    for w in widths:
        src = layout.cell(f"{prefix}_Filler{w}")
        if src is None or src.child_cells():
            sys.exit(f"{prefix}_Filler{w}: missing or not flat")
        for fam, cut in FAMILIES:
            partial = make_cut(layout, src, f"{prefix}_{fam}{w}", set(cut), stack, out)
            if partial:
                sys.exit(f"{prefix}_{fam}{w}: shapes only partly on a cut net: {partial[:5]}")
    with tempfile.TemporaryDirectory() as tmp:
        opts = kdb.SaveLayoutOptions()
        opts.gds2_write_timestamps = False
        out.write(str(Path(tmp) / "cuts.gds"), opts)
        extra = (Path(tmp) / "cuts.gds").read_bytes()
    base = gds_strip(gds.read_bytes(), rf"{prefix}_Powercut\w*")
    gds.write_bytes(gds_append(base, extra))


# --- text views ---------------------------------------------------------------------------------------------

def rename(block, old, new):
    return re.sub(rf"(?<![A-Za-z0-9_]){old}(?![A-Za-z0-9_])", new, block)


def end_lef(text, pos, name):
    return re.compile(rf"^END {re.escape(name)}\n\n*", re.M).search(text, pos).end()


def end_brace(text, pos, name):
    i = text.rindex("{", 0, pos)
    depth = 0
    while True:
        depth += {"{": 1, "}": -1}.get(text[i], 0)
        i += 1
        if depth == 0:
            break
    j = text.index("\n", i) + 1
    while text.startswith("\n", j):
        j += 1
    return j


def end_module(text, pos, name):
    return re.compile(r"^`endcelldefine\n\n?", re.M).search(text, pos).end()


def end_subckt(text, pos, name):
    return re.compile(r"^\.ends\b.*\n(?:\* End of subcircuit definition\.\n)?\n?", re.M | re.I).search(text, pos).end()


def make_lef(block, old, new, cut):
    b = rename(block, old, new)
    for s in cut:
        b, n = re.subn(rf"^  PIN {s}\n.*?^  END {s}\n", "", b, flags=re.M | re.S)
        if n != 1:
            sys.exit(f"{new}: no PIN {s} in the LEF of {old}")
    return b


def make_lib(block, old, new, cut):
    b = rename(block, old, new)
    for s in cut:
        b = re.sub(rf"^[ \t]*pg_pin ?\(\s*\"?{s}\"?\s*\) ?\{{.*?^[ \t]*\}}\n", "", b, flags=re.M | re.S)
    return b


def make_verilog(block, old, new, cut):
    b = rename(block, old, new)
    b = b.replace(f"// type: {old.split('_', 1)[1]}\n", f"// type: {new.split('_', 1)[1]}\n")
    b, n = re.subn(r"Physical I/O filler width ([0-9.]+ um)\.",
                   lambda m: f"Physical I/O power cut width {m.group(1)}, {' and '.join(cut)} cut.", b)
    m = re.search(rf"module {new} \(([^)]*)\);", b)
    if n != 1 or not m:
        sys.exit(f"{new}: unexpected Verilog of {old}")
    ports = [p.strip() for p in m.group(1).split(",") if p.strip() not in cut]
    b = b[:m.start(1)] + ", ".join(ports) + b[m.end(1):]
    for s in cut:
        b = re.sub(rf"^\s*inout {s};[ \t]*\n", "", b, flags=re.M)
    return b


def make_subckt(block, old, new, cut):
    b = rename(block, old, new)
    m = re.search(rf"^\.subckt {new} (.*)$", b, re.M | re.I)
    ports = [p for p in m.group(1).split() if p not in cut]
    b = b[:m.start()] + b[m.start():m.end()].split()[0] + f" {new} " + " ".join(ports) + b[m.end():]
    m = re.search(r"^\*\.PININFO (.*)$", b, re.M)
    if m:
        info = [p for p in m.group(1).split() if p.split(":")[0] not in cut]
        b = b[:m.start(1)] + " ".join(info) + b[m.end(1):]
    return b


def view_rules(prefix):
    return {
        ".lef": (rf"^MACRO ({prefix}_\S+)\n", end_lef, make_lef),
        ".lib": (rf"^[ \t]*cell ?\(\s*\"?({prefix}_[A-Za-z0-9_]+)\"?\s*\) ?\{{", end_brace, make_lib),
        ".v": (rf"^// type: \S+\n(?:.*\n)*?`celldefine\n(?:.*\n)*?module ({prefix}_\S+) \(", end_module,
               make_verilog),
        ".spice": (rf"^\* Library name: .*\n\* Cell name: ({prefix}_\S+)\n", end_subckt, make_subckt),
        ".cdl": (rf"^\*{{20,}}\n\* Library Name: .*\n\* Cell Name:\s+({prefix}_\S+)\n", end_subckt, make_subckt),
    }


def update_text(text, prefix, widths, rule):
    start_re, end_fn, make = rule
    blocks = [(m.group(1), m.start(), end_fn(text, m.end(), m.group(1))) for m in re.finditer(start_re, text, re.M)]
    for name, s, e in reversed(blocks):
        if re.fullmatch(rf"{prefix}_Powercut\w*", name):
            text = text[:s] + text[e:]
    blocks = [(m.group(1), m.start(), end_fn(text, m.end(), m.group(1))) for m in re.finditer(start_re, text, re.M)]
    fillers = {n: (s, e) for n, s, e in blocks if re.fullmatch(rf"{prefix}_Filler\d+", n)}
    last = max(e for s, e in fillers.values())
    new = []
    for fam, cut in FAMILIES:
        for w in widths:
            s, e = fillers[f"{prefix}_Filler{w}"]
            new.append(make(text[s:e], f"{prefix}_Filler{w}", f"{prefix}_{fam}{w}", cut))
    return text[:last] + "".join(new) + text[last:]


def write_text_views(lib, prefix, widths):
    rules = view_rules(prefix)
    files = [f for d in ("lef", "lib", "verilog", "spice", "cdl") for f in sorted((lib / d).glob("*"))
             if f.suffix in rules]
    for f in files:
        raw = f.read_bytes()
        newline = "\r\n" if b"\r\n" in raw else "\n"
        text = raw.decode("utf-8").replace("\r\n", "\n")
        f.write_bytes(update_text(text, prefix, widths, rules[f.suffix]).replace("\n", newline).encode("utf-8"))


def cut_note(text, old, new, cut):
    """The filler's note, naming the cut instead of the filler and leaving the cut supplies out of those that pass."""
    head = f"-) {old}: filler cell."
    passing = re.search(r"\n-\) (\w+(?: and \w+)*) pass(?:es)? through the cell\.", text)
    if text.count(head) != 1 or not passing:
        sys.exit(f"{old}.sch: no note '{head} ... pass through the cell.' to write the note of {new} from")
    what = " and ".join(cut)
    text = text.replace(head, f"-) {new}: power cut of {what}: the cell has "
                        + (f"no {what} port." if len(cut) == 1 else "neither port."))
    passing = re.search(r"\n-\) (\w+(?: and \w+)*) pass(?:es)? through the cell\.", text)
    left = [s for s in passing.group(1).split(" and ") if s not in cut]
    line = f"\n-) {' and '.join(left)} {'passes' if len(left) == 1 else 'pass'} through the cell." if left else ""
    return text[:passing.start()] + line + text[passing.end():]


def write_xschem(lib, prefix, widths):
    """Each cut symbol and schematic is the filler's without the pins of the cut supplies, its note rewritten."""
    for path in list((lib / "sym" / "xschem").glob(f"{prefix}_Powercut*")) + \
            list((lib / "sch" / "xschem").glob(f"{prefix}_Powercut*")):
        path.unlink()
    for fam, cut in FAMILIES:
        for w in widths:
            old, new = f"{prefix}_Filler{w}", f"{prefix}_{fam}{w}"
            sym = (lib / "sym/xschem" / f"{old}.sym").read_text(encoding="utf-8").split("\n")
            gone = []
            for ln in sym:
                m = re.match(r"^B 5 (\S+) (\S+) (\S+) (\S+) .*?\bname=([^\s}]+)", ln)
                if m and m.group(5) in cut:
                    x1, y1, x2, y2 = (float(m.group(k)) for k in range(1, 5))
                    gone.append(((x1 + x2) / 2, (y1 + y2) / 2))
            keep = [ln for ln in sym
                    if not (ln.startswith("B 5 ") and re.search(r"\bname=([^\s}]+)", ln).group(1) in cut)
                    and not (ln.startswith("T {") and ln[3:].split("}")[0] in cut)
                    and not (ln.startswith("L 4 ") and (float(ln.split()[2]), float(ln.split()[3])) in gone)]
            (lib / "sym/xschem" / f"{new}.sym").write_text("\n".join(keep), encoding="utf-8", newline="\n")
            sch = (lib / "sch/xschem" / f"{old}.sch").read_text(encoding="utf-8").split("\n")
            pins = set()
            pin_re = re.compile(r"^C \{(?:devices/)?(?:ipin|opin|iopin)\.sym\} (\S+) (\S+) .*?\blab=([^\s}]+)")
            for ln in sch:
                m = pin_re.match(ln)
                if m and m.group(3) in cut:
                    pins.add((float(m.group(1)), float(m.group(2))))
            wires, far = set(), set()
            for i, ln in enumerate(sch):
                if ln.startswith("N "):
                    x1, y1, x2, y2 = map(float, ln.split()[1:5])
                    if (x1, y1) in pins or (x2, y2) in pins:
                        wires.add(i)
                        far.add((x2, y2) if (x1, y1) in pins else (x1, y1))
            out = []
            for i, ln in enumerate(sch):
                m = pin_re.match(ln)
                if (m and m.group(3) in cut) or i in wires:
                    continue
                m = re.match(r"^C \{(?:devices/)?noconn\.sym\} (\S+) (\S+) ", ln)
                if m and (float(m.group(1)), float(m.group(2))) in far:
                    continue
                out.append(ln)
            (lib / "sch/xschem" / f"{new}.sch").write_text(cut_note("\n".join(out), old, new, cut), encoding="utf-8",
                                                           newline="\n")


def write_celllist(lib, prefix, widths):
    path = lib / "doc" / f"{prefix}_io.celllist"
    raw = path.read_bytes()
    newline = b"\r\n" if b"\r\n" in raw else b"\n"
    lines = [ln for ln in raw.split(newline) if not re.fullmatch(rf"{prefix}_Powercut\w*".encode(), ln)]
    i = lines.index(f"{prefix}_Filler10000".encode()) + 1
    new = [f"{prefix}_{fam}{w}".encode() for fam, _ in FAMILIES for w in widths]
    path.write_bytes(newline.join(lines[:i] + new + lines[i:]))


def generate(lib, prefix, widths):
    write_gds(lib / "gds" / f"{prefix}_io.gds", prefix, widths)
    write_text_views(lib, prefix, widths)
    write_xschem(lib, prefix, widths)
    write_celllist(lib, prefix, widths)


def main():
    ap = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    ap.add_argument("pdk_dir", type=Path)
    ap.add_argument("--widths", type=int, nargs="+", default=WIDTHS)
    ap.add_argument("--check", action="store_true", help="regenerate in a temporary copy and compare")
    args = ap.parse_args()
    prefix = args.pdk_dir.resolve().name.replace("ihp-", "")
    lib = args.pdk_dir / "libs.ref" / f"{prefix}_io"
    if not lib.is_dir():
        print(f"{args.pdk_dir}: no IO library, nothing to do")
        return 0
    if not args.check:
        generate(lib, prefix, args.widths)
        print(f"{lib}: {len(FAMILIES) * len(args.widths)} power cuts written")
        return 0
    with tempfile.TemporaryDirectory() as tmp:
        copy = Path(tmp) / lib.name
        shutil.copytree(lib, copy)
        generate(copy, prefix, args.widths)
        differ = []
        for f in sorted(p for p in copy.rglob("*") if p.is_file()):
            rel = f.relative_to(copy)
            if not (lib / rel).is_file() or not filecmp.cmp(f, lib / rel, shallow=False):
                differ.append(str(rel))
        # a cut view in the library that the regeneration no longer writes
        differ += [str(p.relative_to(lib)) for p in lib.rglob("*")
                   if p.is_file() and not (copy / p.relative_to(lib)).exists()]
    for d in differ:
        print("DIFFERS:", d)
    print(f"{lib}: power cuts {'stale, run io_powercuts.py ' + str(args.pdk_dir) if differ else 'up to date'}")
    return 1 if differ else 0


if __name__ == "__main__":
    sys.exit(main())
