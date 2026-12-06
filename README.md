# Caravel_Kria

## Creating the project

``` tcl
   vivado -source vivado/caravel_generate.tcl -tclargs nexys_a7   # -> vivado/project/caravel_nexys/
```

``` tcl
   vivado -source vivado/caravel_generate.tcl -tclargs kria_kr26   # -> vivado/project/caravel_kria/
```

The Nexys A7-100t and Kria KR260 board files must be installed before creating the project; both are in the Xilinx board store.

Each run deletes that target's project and rebuilds it from `vivado/config/`. Projects are never committed, so a change only lasts if it is in one of the files below.

## Changing things

| To change | Edit | Regenerate? |
| --- | --- | --- |
| RTL, testbenches | the files under `rtl/` and `testbenches/` (the project points at them, so editing in Vivado is fine) | only when adding or removing files |
| Which files are in the project, simulation suites | `vivado/config/sources.tcl` | yes |
| Pins and timing | `vivado/constraints/*.xdc` (also edited in place) | no |
| Part, board, top, constraint list, per-target IP settings | `vivado/config/targets/<target>.tcl` | yes |
| Kria block design | `vivado/config/bd/caravel_kria.tcl` | yes |
| IP (`bram`, `clk_fix`) | `vivado/ip/*/*.xci` | yes |

### Block design

The `.bd` file inside the project is generated output. To change the design:

1. Open the project and edit the block design in the Vivado GUI as usual.
2. Vivado prints the Tcl for every action in the Tcl Console (`create_bd_cell`, `set_property`, `connect_bd_net`, ...). Copy those commands into `vivado/config/bd/caravel_kria.tcl`, above `validate_bd_design`.
3. Regenerate the project and check that the block design comes out the same.
4. Commit only the script.

Small changes can be typed straight into the script without step 1. Do not replace the script with a `write_bd_tcl` export: it is several hundred lines of board-preset values that the script already gets from `apply_board_preset`.

If a new top-level port is added, give it pins in `vivado/constraints/caravel_kria.xdc`. Block design ports are named `<caravel port>_0`.

### IP

The project works on a copy of each `.xci`, so re-customizing an IP in the GUI does not touch the repository.

- A setting that only one board needs goes in `target(ip_config)` in that target's file (see `clk_fix` in `kria_kr26.tcl`).
- A change for every board: re-customize the IP in the GUI, then copy `vivado/project/<project>/<project>.srcs/sources_1/ip/<name>/<name>.xci` over the one in `vivado/ip/`.

## Kria notes

- The clock comes from the Zynq PS (`pl_clk0`), so the PS must be booted for Caravel to run.
- Caravel reset is PS EMIO GPIO 0 (PS GPIO pin 78), active high.
- The 7-segment outputs are not connected on the Kria.
