# =========================================================================================
# Copyright 2026 IHP PDK Authors
#
# Licensed under the Apache License, Version 2.0 (the "License");
# you may not use this file except in compliance with the License.
# You may obtain a copy of the License at
#
#     https://www.apache.org/licenses/LICENSE-2.0
#
# Unless required by applicable law or agreed to in writing, software
# distributed under the License is distributed on an "AS IS" BASIS,
# WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
# See the License for the specific language governing permissions and
# limitations under the License.
# =========================================================================================

"""Module to automatically generate a bondpad and create GDS and LEF files.

Can be used in Klayout's batch mode. For example:

# Generate GDS only:
klayout -n sg13cmos5l -zz -r bondpad.py \
        -rd diameter=70.0 -rd shape=square -rd output=macros/bondpad_70x70.gds.gz

# Generate both GDS and LEF:
klayout -n sg13cmos5l -zz -r bondpad.py \
        -rd diameter=70.0 -rd shape=square -rd output=macros/bondpad_70x70.gds.gz \
        -rd lef_output=macros/bondpad_70x70.lef

# LEF output features:
# - MACRO with CLASS COVER, the class that OpenROAD accepts for a bondpad
# - PIN PAD on TopMetal1 (bondable surface)
# - OBS (obstructions) over the whole bondpad from bottom_metal (default Metal1) to TopMetal1
# - Proper SG13CMOS5L layer names matching tech.lef
#
# The PCell is drawn around its center. With a LEF the lower left corner of the GDS is moved to the
# origin, where the LEF has it. Without a LEF the GDS stays centered.
"""
# pylint: disable=import-error
import math
import pathlib
import sys
import pya
import klayout.db

LIB = 'SG13_dev'
PCELL = 'bondpad'

# SG13CMOS5L metal stack layer names (must match sg13cmos5l_tech.lef)
METAL_LAYERS = ['Metal1', 'Metal2', 'Metal3', 'Metal4', 'TopMetal1']
# Lowest metal that the PCell draws by default
PCELL_BOTTOM_METAL = 3


def generate_lef(cell_name: str, width: float, height: float, shape: str, lef_path: str,
                 bottom_metal: int = 1):
    """Generate LEF file for a bondpad macro.

    :param cell_name: Name of the macro (e.g., 'bondpad_70x70')
    :param width: Width of the drawn bondpad in microns
    :param height: Height of the drawn bondpad in microns
    :param shape: Shape of the bondpad ('square', 'octagon', 'circle')
    :param lef_path: Output path for the LEF file
    :param bottom_metal: Lowest metal layer to block (1-4, default 1)
    """
    # Distance of the pin rectangles from the sides, as a part of the width and the height.
    # The rectangles must stay inside the metal, the corners of an octagon and a circle are cut.
    octagon = (1 - 1 / (math.sqrt(2) + 1)) / 2
    circle = (1 - 1 / math.sqrt(2)) / 2
    # Corners of the circle next to its rightmost and topmost one, it is drawn with 64 corners
    near, far = (1 - math.cos(math.pi / 32)) / 2, (1 - math.sin(math.pi / 32)) / 2
    pin_insets = {
        'square': [(0.0, 0.0)],
        'octagon': [(octagon, 0.0), (0.0, octagon)],
        'circle': [(circle, circle), (near, far), (far, near)],
    }

    # Create directory
    pathlib.Path(lef_path).parent.mkdir(parents=True, exist_ok=True)

    with open(lef_path, 'w', encoding='utf-8') as f:
        # LEF header
        f.write("VERSION 5.7 ;\n")
        f.write("NOWIREEXTENSIONATPIN ON ;\n")
        f.write("DIVIDERCHAR \"/\" ;\n")
        f.write("BUSBITCHARS \"[]\" ;\n")
        f.write("\n")

        # MACRO definition
        f.write(f"MACRO {cell_name}\n")
        f.write("  CLASS COVER ;\n")
        f.write(f"  FOREIGN {cell_name} ;\n")
        f.write("  ORIGIN 0.000 0.000 ;\n")
        f.write(f"  SIZE {width:.3f} BY {height:.3f} ;\n")
        f.write("\n")

        # PIN definition - PAD on TopMetal1
        f.write("  PIN PAD\n")
        f.write("    DIRECTION INOUT ;\n")
        f.write("    USE SIGNAL ;\n")
        f.write("    PORT\n")
        f.write("      LAYER TopMetal1 ;\n")
        for inset_x, inset_y in pin_insets[shape]:
            # Round to the 5 nm grid, towards the inside
            left = math.ceil(inset_x * width / 0.005 - 1e-6) * 0.005
            bottom = math.ceil(inset_y * height / 0.005 - 1e-6) * 0.005
            f.write(f"        RECT {left:.3f} {bottom:.3f} "
                    f"{width - left:.3f} {height - bottom:.3f} ;\n")
        f.write("    END\n")
        f.write("  END PAD\n")
        f.write("\n")

        # OBS (Obstructions) - block routing on metal layers
        f.write("  OBS\n")

        # Block the whole pad on every layer that the PCell draws, also over it on TopMetal1
        for layer_name in METAL_LAYERS[min(bottom_metal, PCELL_BOTTOM_METAL) - 1:]:
            f.write(f"    LAYER {layer_name} ;\n")
            f.write(f"      RECT 0.000 0.000 {width:.3f} {height:.3f} ;\n")

        f.write("  END\n")
        f.write(f"END {cell_name}\n")
        f.write("\n")
        f.write("END LIBRARY\n")

    print(f"LEF written to: {lef_path}")


def generate_bondpad(diameter: float, shape: str, output: str,
                     lef_output: str = None, bottom_metal: int = 1):
    """Function to create a new layout, add the bondpad PCell to a top cell called
    similar to the filename and save it somewhere on the filesystem.

    :param diameter: Diameter of the bondpad in microns.
    :param shape: Shape of the bondpad ('square', 'octagon', 'circle').
    :param output: Path and name of the GDS file to write.
    :param lef_output: Optional path for LEF file output.
    :param bottom_metal: Lowest metal layer to block in the LEF (1-4, default 1).
    """
    layout = klayout.db.Layout(True)
    layout.dbu = 0.001

    lib = pya.Library.library_by_name(LIB, 'sg13cmos5l')
    pcell_decl = lib.layout().pcell_declaration(PCELL)

    cell_name = pathlib.Path(output).resolve().name.split('.')[0]
    top_cell = layout.cell(layout.add_cell(cell_name))
    pcell = layout.add_pcell_variant(lib, pcell_decl.id(),
        {'diameter': f'{diameter}u', 'shape': shape})
    box = layout.cell(pcell).bbox()
    offset = klayout.db.Trans(-box.left, -box.bottom) if lef_output else klayout.db.Trans()
    top_cell.insert(klayout.db.CellInstArray(pcell, offset))

    # Create directory where the bondpad should be written to.
    pathlib.Path(output).parent.mkdir(parents=True, exist_ok=True)

    layout.write(output)
    print(f"GDS written to: {output}")

    # Generate LEF if requested
    if lef_output:
        generate_lef(cell_name, box.width() * layout.dbu, box.height() * layout.dbu, shape,
                     lef_output, bottom_metal=bottom_metal)

# Handle command-line arguments passed via -rd

try:
    diameter  # noqa: F821 - defined by klayout -rd
except NameError:
    print("Missing diameter argument. Please define '-rd diameter=<diameter>'")
    sys.exit(1)

try:
    shape  # noqa: F821 - defined by klayout -rd
except NameError:
    shape = 'octagon'  # pylint: disable=invalid-name

allowed_shapes = ('octagon', 'square', 'circle')
if shape not in allowed_shapes:
    print(f"Illegal bondpad shape. Allowed are {','.join(allowed_shapes)}")
    sys.exit(1)

try:
    output  # noqa: F821 - defined by klayout -rd
except NameError:
    print("Missing output argument. Please define '-rd output=<path-to-bondpad>'")
    sys.exit(1)

# Optional LEF output
try:
    lef_output  # noqa: F821 - defined by klayout -rd
except NameError:
    lef_output = None  # pylint: disable=invalid-name

# Optional bottom metal (default: Metal1)
try:
    bottom_metal  # noqa: F821 - defined by klayout -rd
    bottom_metal = int(bottom_metal)
except NameError:
    bottom_metal = 1  # pylint: disable=invalid-name

if bottom_metal < 1 or bottom_metal > 4:
    print(f"Invalid bottom_metal={bottom_metal}. Must be 1-4.")
    sys.exit(1)

# Generate bondpad GDS and optionally LEF
generate_bondpad(diameter, shape, output,  # pylint: disable=undefined-variable
                 lef_output=lef_output,
                 bottom_metal=bottom_metal)
