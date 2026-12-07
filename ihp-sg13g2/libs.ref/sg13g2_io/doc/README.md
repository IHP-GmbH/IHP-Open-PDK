This is the sg13g2_io library. The following files are included in this library:

* `doc`:
  * `README.md`: this file
  * `InputPerformance.html`: simulation results for input bandwidth and duty ratio.
  * `DriveStrengthSim.html`: simulation of drive strength of the output drivers.
* `gds/sg13g2_io.gds`: GDS view of the IO cells
* `spice/sg13g2_io.spice`: spice netlists of the IO cells
* `lef/sg13g2_io.lef`: LEF view of the IO cells
* `lib/sg13g2_io_dummy.lib`: dummy liberty view of the IO cells.  
  This file only contains enough information to get the OpenROAD flow going; no timing
  or power data is available in this file.

These files are generated from python scripts of the Chips4Makers based IHP SG13G2
PDK. The code can be found in the
[c4m-pdk-ihpsg13g2](https://gitlab.com/Chips4Makers/c4m-pdk-ihpsg13g2.git) repo.
This library is built from version `0.0.4` of that source code.
The `README.md` file of this project explains how to use the code in there. The whole
build of the files plus preparation of the files described above for upstreaming can be
generated with the command `pdm doit patch4upstream`.

It also contains externally contributed files:

* cdl/sg13g2_io.cdl: CDL netlist
* verilog/sg13g2_io.v: Verilog netlist
* lib/sg13g2_io_*.lib: Liberty files with timing
* lef/sg13g2_io_notracks.lef: LEF view without the supply rails as pins
* sym/xschem, sch/xschem: Xschem symbols and schematics of all cells. The pad symbols show what the pad contains, and the pins of every symbol and schematic are in the port order of `spice/sg13g2_io.spice`.

18.06.2026  I/O Update 2 resolved issues:
==========================================================================================
	  - VIH/VIL input threshold parameters are fixed (cdl and layout) to be in spec.
	  - Receiver (input): Delay balance is fixed (cdl and layout).
	  - Issue #401. Analog Pad current capability is improved.
	  - Issue #385. M2 connections in ground pads are improved.
	  - Issue #419. Antenna diode structures were added to core inputs (layout fix).
	  - Issue #835. Layout of edges of cells is aligned to provide abutment without DRC errors.
	  - Issue #676. Liberty models are updated. New look-up tables with increased loads are used. Fillers and corner are added in Liberty and verilog model.
	  - Issue #909. Contacts are added in Filler200 cell.
	  - Celllist is updated: subblocks are not library cells.
	  - "sg13g2_Galery" top layout is removed from GDS 2 layout view.
	  - CDL netlist is regenerated.
	  - SPICE netlist is regenerated and renamed to "sg13g2_io.spice" to align the naming with sg13g2_stdcell library.
	  - Pin direction in LEF is fixed.

## Additions to the generated views

The following additions are not produced by the generator above. A regeneration of the views has to carry them again.

### `padbare` on `IOPadAnalog`

`padbare` is the core-side end of the pad metal (Metal2 and Metal3, x 26.105 to 50.875 um at the top edge of the cell), the same conductor as `pad`. It exists for digital-on-top flows such as LibreLane: once a bond pad sits on `pad`, OpenROAD treats that net as special and does not route the core side to it, and the other core-side pin `padres` passes the secondary protection (about 587 Ohm).

In the LEF, the core-side port of `pad` is now the pin `padbare` with the same Metal2 and Metal3 shapes, so `pad` keeps only its port at the bond pad. `padres` is unchanged. A design that connected core logic to `pad` connects it to `padbare` now. The Liberty, Verilog and SPICE views and the Xschem symbol carry `padbare` as well. The SPICE subcircuit and the Xschem schematic tie it to `pad` through a resistor `Rpadbare` of 1 mOhm, which stays in every netlist, for LVS too. The GDS and the CDL have no `padbare`, as both describe the drawn metal. An LVS of a chip against its layout therefore aliases `padbare` to `pad` and drops `Rpadbare`.

### Power cuts

Power-cut cells separate supply domains in the IO ring. Each is the filler of the same width with the cut supplies removed on every layer: rails, vias, N-well taps and N-wells. The grounds `vss` and `iovss` run through every cut.

| Cell | Cuts | Widths |
| --- | --- | --- |
| `sg13g2_PowercutVdd<w>` | `vdd` | 1000, 2000, 4000, 10000 (5, 10, 20, 50 um) |
| `sg13g2_PowercutIOVdd<w>` | `iovdd` | 1000, 2000, 4000, 10000 |
| `sg13g2_Powercut<w>` | `vdd` and `iovdd` | 1000, 2000, 4000, 10000 |

The narrowest cut is 5 um. Narrower cuts leave the N-wells of the neighbour cells, now on different nets, closer than rule NW.b1 (1.8 um) allows. The cells derive from the power cuts of [p-fath/ihp-sg13g2_padlibrary_extension](https://github.com/p-fath/ihp-sg13g2_padlibrary_extension) (Apache-2.0) and are drawn again from the current fillers. Unlike those, they keep the `sub!` labels that mark the `ptap1` devices for LVS. LibreLane does not place them as IO fillers (`PAD_FILLERS` lists the fillers only), a design places them where it splits the ring.

`ihp-common/libs.qa/io/io_powercuts.py` of the repository generates the cells in every view of this library and replaces them after a change of the fillers (`io_powercuts.py ihp-sg13g2`). `make test-IO-powercuts PDK=ihp-sg13g2` fails when they no longer match a regeneration.

Every domain that a cut creates needs its own supply pad: an `IOPadVdd` for each `vdd` domain and an `IOPadIOVdd` for each `iovdd` domain, since these pads carry the ESD clamps of their supply.

### ESD

The ESD protection of the IO cells uses `iovss` as the discharge ground. `IOPadVdd` clamps `vdd` to `iovss`, and a discharge from `vdd` to `vss` passes that clamp and a diode from `iovss` to `vss`. Every cell ties `vss` and `iovss` to the substrate, which keeps them at the same potential. Connect `vss` and `iovss` in the package where possible, see [issue 1247](https://github.com/IHP-GmbH/IHP-Open-PDK/issues/1247).
