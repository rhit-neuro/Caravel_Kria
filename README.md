# Caravel_Kria

Initialize repo using 
``` tcl
   vivado -source vivado/caravel_generate.tcl -tclargs nexys_a7   # -> vivado/project/caravel_nexys/
```
``` tcl
   vivado -source vivado/caravel_generate.tcl -tclargs kria_kr26   # -> vivado/project/caravel_kria/
```
(The Nexys A7-100t and Kria KR260 board files must be installed before creating the project; both are in the Xilinx board store.)

Projects are generated from `vivado/config/` and are never committed. Re-run the script instead of editing a project by hand.

Kria notes:

- The block design is built from `vivado/config/bd/caravel_kria.tcl`.
- The clock comes from the Zynq PS (`pl_clk0`), so the PS must be booted for Caravel to run.
- Caravel reset is PS EMIO GPIO 0 (PS GPIO pin 78), active high.
