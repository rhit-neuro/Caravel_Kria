# CLAUDED
# Kria KR260 (K26 SOM). Caravel sits in a block design next to the Zynq PS,
# which supplies the clock and the reset (see vivado/config/bd/caravel_kria.tcl).
set target(proj_name)   caravel_kria
set target(part)        xck26-sfvc784-2LV-c
set target(board_part)  xilinx.com:kr260_som:part0:2.0
set target(board_connections) {som240_1_connector xilinx.com:kr260_carrier:som240_1_connector:1.0}

# Block design script, and the wrapper it produces as the project top.
set target(bd)          vivado/config/bd/caravel_kria.tcl
set target(top)         caravel_kria_wrapper

set target(constraints) {vivado/constraints/caravel_kria.xdc}
# Implementation only: these reach inside caravel_0, which is a black box while
# the top level is synthesized (the block design cells are synthesized out of context).
set target(constraints_impl) {vivado/constraints/caravel_kria_timing.xdc}

set target(ip)          {vivado/ip/bram/bram.xci vivado/ip/clk_fix_1/clk_fix.xci}
# Per-target IP settings, applied to the project's copy of the IP. clk_fix is
# fed by the PS clock here, not by a pin: no input buffer, and no create_clock
# of its own on top of clk_pl_0 (that was methodology TIMING-2 / TIMING-4).
# Nothing is timed between clk_pl_0 and the 12 MHz output, so phase alignment
# (and its feedback BUFG) is off too.
set target(ip_config) {
    clk_fix {CONFIG.PRIM_SOURCE No_buffer CONFIG.USE_PHASE_ALIGNMENT false}
}
