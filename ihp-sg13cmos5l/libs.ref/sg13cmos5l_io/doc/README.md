This is the sg13cmos5l_io library: the IO cells of SG13G2 (`ihp-sg13g2/libs.ref/sg13g2_io`) on the five-metal stack of SG13CMOS5L (Metal1 to Metal4, TopMetal1), with the cells renamed from `sg13g2_` to `sg13cmos5l_`. The SPICE and CDL netlists, the Liberty files and the Xschem views equal those of SG13G2 apart from the names. The GDS and the LEF differ where SG13G2 uses Metal5 and TopMetal2. The following files are included:

* `doc/sg13cmos5l_io.celllist`: the cells of the library
* `gds/sg13cmos5l_io.gds`: GDS view of the IO cells
* `lef/sg13cmos5l_io.lef`: LEF view, `lef/sg13cmos5l_io_notracks.lef` without the supply rails as pins
* `lib/sg13cmos5l_io_*.lib`: Liberty files with timing, `lib/sg13cmos5l_io_dummy.lib` without
* `spice/sg13cmos5l_io.spice`: SPICE netlists of the IO cells
* `cdl/sg13cmos5l_io.cdl`: CDL netlists of the IO cells
* `verilog/sg13cmos5l_io.v`: Verilog models
* `sym/xschem`, `sch/xschem`: Xschem symbols and schematics of all cells. The pad symbols show what the pad contains, and the pins of every symbol and schematic are in the port order of `spice/sg13cmos5l_io.spice`.

## `padbare` on `IOPadAnalog`

`padbare` is the core-side end of the pad metal (Metal2 and Metal3, x 26.105 to 50.875 um at the top edge of the cell), the same conductor as `pad`. It exists for digital-on-top flows such as LibreLane: once a bond pad sits on `pad`, OpenROAD treats that net as special and does not route the core side to it, and the other core-side pin `padres` passes the secondary protection (about 587 Ohm).

In the LEF, the core-side port of `pad` is now the pin `padbare` with the same Metal2 and Metal3 shapes, so `pad` keeps only its port at the bond pad. `padres` is unchanged. A design that connected core logic to `pad` connects it to `padbare` now. The Liberty, Verilog and SPICE views and the Xschem symbol carry `padbare` as well. The SPICE subcircuit and the Xschem schematic tie it to `pad` through a resistor `Rpadbare` of 1 mOhm, which stays in every netlist, for LVS too. The GDS and the CDL have no `padbare`, as both describe the drawn metal. An LVS of a chip against its layout therefore aliases `padbare` to `pad` and drops `Rpadbare`.

## Power cuts

Power-cut cells separate supply domains in the IO ring. Each is the filler of the same width with the cut supplies removed on every layer: rails, vias, N-well taps and N-wells. The grounds `vss` and `iovss` run through every cut.

| Cell | Cuts | Widths |
| --- | --- | --- |
| `sg13cmos5l_PowercutVdd<w>` | `vdd` | 1000, 2000, 4000, 10000 (5, 10, 20, 50 um) |
| `sg13cmos5l_PowercutIOVdd<w>` | `iovdd` | 1000, 2000, 4000, 10000 |
| `sg13cmos5l_Powercut<w>` | `vdd` and `iovdd` | 1000, 2000, 4000, 10000 |

The narrowest cut is 5 um. Narrower cuts leave the N-wells of the neighbour cells, now on different nets, closer than rule NW.b1 (1.8 um) allows. The cells follow the SG13G2 power cuts of [p-fath/ihp-sg13g2_padlibrary_extension](https://github.com/p-fath/ihp-sg13g2_padlibrary_extension) (Apache-2.0) and are drawn from the SG13CMOS5L fillers. LibreLane does not place them as IO fillers (`PAD_FILLERS` lists the fillers only), a design places them where it splits the ring.

`ihp-common/libs.qa/io/io_powercuts.py` of the repository generates the cells in every view of this library and replaces them after a change of the fillers (`io_powercuts.py ihp-sg13cmos5l`). `make test-IO-powercuts PDK=ihp-sg13cmos5l` fails when they no longer match a regeneration.

Every domain that a cut creates needs its own supply pad: an `IOPadVdd` for each `vdd` domain and an `IOPadIOVdd` for each `iovdd` domain, since these pads carry the ESD clamps of their supply.

## ESD

The ESD protection of the IO cells uses `iovss` as the discharge ground. `IOPadVdd` clamps `vdd` to `iovss`, and a discharge from `vdd` to `vss` passes that clamp and a diode from `iovss` to `vss`. Every cell ties `vss` and `iovss` to the substrate, which keeps them at the same potential. Connect `vss` and `iovss` in the package where possible, see [issue 1247](https://github.com/IHP-GmbH/IHP-Open-PDK/issues/1247).
