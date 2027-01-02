# Compilation and installation of verilog-a models for ngspice and Xyce


Each model should be placed in a separate directory like `psp103`
If you are going to add a new model place it in a separate directory and edit the build script.

In order to compile the Verilog-A models for ngspice use the following command:

```
./openvaf-compile-va.sh

```
The binaries will be generated in the following direcotry
`$PDK_ROOT/$PDK/libs.tech/ngspice/osdi/` and referenced in `.spiceinit`

If you would like to compile the models for xyce just run the script:

```
./adms-compile-va.sh

```

The binaries are placed in the default location `$PDK_ROOT/$PDK/libs.tech/xyce/plugins`


You can use the adms models using `-plugin` options in Xyce as follows:
```
Xyce -plugin  $PDK_ROOT/$PDK/libs.tech/xyce/plugins/Xyce_Plugin_PSP103_VA.so your_netlist.spice

```

Xyce uses only one `-plugin` option. Two plugins go into it with a comma between them:

| Plugin | Devices |
|---|---|
| `Xyce_Plugin_PSP103_VA.so` | MOS transistors, MOS capacitors |
| `Xyce_Plugin_r3_cmc.so` | `rsil`, `rppd`, `rhigh` |
| `Xyce_Plugin_mosvar.so` | `sg13_hv_svaricap` |

Xyce 7.10 cannot load all three at once, it stops with `Failed to load plugin`. A netlist with
MOS, poly resistors and varactor needs one combined plugin. Build it in this directory:

```
(
set -e
mkdir -p ../xyce/plugins
tmp=$(mktemp -d ./all.XXXXXXXX)
cp psp103/*.va psp103/*.include r3_cmc/*.va r3_cmc/*.include mosvar/*.va "$tmp"
cd "$tmp"
buildxyceplugin -o Xyce_Plugin_all psp103.va r3_cmc.va mosvar.va ../../xyce/plugins
cd ..
rm -r "$tmp"
)
```

Then load only this one, with `-plugin $PDK_ROOT/$PDK/libs.tech/xyce/plugins/Xyce_Plugin_all.so`.
The same lines work in `ihp-sg13cmos5l/libs.tech/verilog-a`.

## AC analysis of large netlists in Xyce

From 5000 unknowns on, the default AC solver of Xyce 7.10 is not accurate for small currents at low
frequencies. At 1 MHz the loss of `cap_cmomi` and `cap_rfcmim` can have the wrong sign, and the current
of `sg13_hv_svaricap` can be wrong by several percent. We saw no such error in DC and transient. Add
this line to the netlist:

```
.options linsol-ac type=klu
```

