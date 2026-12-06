#==============================================================================
# caravel_kria_timing.xdc -- timing constraints for the KR260 build
#
# IMPLEMENTATION ONLY. These reference cells inside the caravel module
# reference, which is a black box during top-level synthesis. The target config
# lists this file under target(constraints_impl), which makes
# caravel_generate.tcl add it with used_in_synthesis = false.
#
# No Tcl control flow (if/for/concat) -- XDC does not allow it.
# Hierarchy below assumes the BD instance caravel_kria_i/caravel_0 (taken from
# the routed timing report). >>> Update if you rename the BD cell.
#
# Methodology warnings that remain on purpose (report_methodology):
#   TIMING-14  LUT on the clock tree. Caravel muxes clocks in logic: csclk
#              (SPI SCK / wishbone back door), the hkspi clock, and serial_clock
#              (normal / bit-bang). Only an RTL change removes these.
#   TIMING-47  Clock groups between clocks derived from the same source. See
#              "Asynchronous domains" below for why the cut is safe.
#   TIMING-9/10, LUTAR-1  Caravel's own CDC and async-reset structure.
#   HPDR-1/2   inout pads that this build only drives or only reads.
#==============================================================================

#------------------------------------------------------------------------------
# Tunables (ns) -- copied unchanged from the Nexys file
#------------------------------------------------------------------------------
set hk_sck_period      100.0   ;# 10 MHz, as in the upstream SDC. Use your host's real max SCK.
set hk_host_tco_max    15.0    ;# >>> VERIFY host + board delay on SDI/CSB
set hk_host_tco_min    0.0
set hk_host_tsu        10.0    ;# >>> VERIFY host setup on SDO incl. board
set hk_host_th         0.0
set io_in_max          10.0
set io_in_min          0.0
set io_out_max         10.0
set io_out_min         -2.0
set flash_tsu          3.0     ;# >>> VERIFY all flash numbers against the flash module's datasheet
set flash_th           3.0
set flash_tv_max       8.0
set flash_tho_min      2.0
set flash_trace_max    0.3
set flash_trace_min    0.1
# The Nexys file added the STARTUPE2 CCLK delay to the flash input path. That
# primitive is gone, so these are 0 now.
set flash_cclk_dly_max 0.0
set flash_cclk_dly_min 0.0

set hk  caravel_kria_i/caravel_0/inst/chip_core/housekeeping
set mmcm_out caravel_kria_i/caravel_0/inst/clk_fix/inst/mmcme4_adv_inst/CLKOUT0

#------------------------------------------------------------------------------
# Clocks
#------------------------------------------------------------------------------
# pl_clk0 (clk_pl_0, 100 MHz) is created by the PS IP's own constraints.
# The core clock (clk_out1_clk_fix, 12 MHz) is derived from it by the MMCM
# inside clk_fix. It is auto-derived, so it is looked up by its source pin and
# not by name (methodology TIMING-28).
# clk_fix must not create a primary clock of its own on clk_in1 (TIMING-2 /
# TIMING-4): the Kria target sets its PRIM_SOURCE to No_buffer for that.
set core_clk [get_clocks -of_objects [get_pins $mmcm_out]]

create_clock -name housekeeping_spi_clk -period $hk_sck_period [get_ports {mprj_io_0[4]}]

# GPIO serial-chain clocks (flop outputs feeding mux-selected clock pins).
create_generated_clock -name hk_serial_clk_pre  -source [get_pins $hk/serial_clock_pre_reg/C] -divide_by 2 [get_pins $hk/serial_clock_pre_reg/Q]
create_generated_clock -name hk_serial_clk_bb   -source [get_pins $hk/serial_bb_clock_reg/C]  -divide_by 2 [get_pins $hk/serial_bb_clock_reg/Q]
create_generated_clock -name hk_serial_load_pre -source [get_pins $hk/serial_load_pre_reg/C]  -divide_by 2 [get_pins $hk/serial_load_pre_reg/Q]
create_generated_clock -name hk_serial_load_bb  -source [get_pins $hk/serial_bb_load_reg/C]   -divide_by 2 [get_pins $hk/serial_bb_load_reg/Q]

# Wishbone back-door clock: csclk = wbbd_busy ? wbbd_sck : SPI SCK, and csclk
# clocks ~660 housekeeping config registers. wbbd_sck is the clock; wbbd_busy
# is only the mux select, so it gets no clock of its own.
create_generated_clock -name hk_wbbd_sck  -source [get_pins $hk/wbbd_sck_reg/C]  -divide_by 2 [get_pins $hk/wbbd_sck_reg/Q]

# QSPI flash clock. Worst case = core clock / 2. No STARTUPE2/USRCCLKO any more,
# so it is defined on the flash_clk_0 port.
# >>> VERIFY flash_sck shows up in report_clocks.
create_generated_clock -name flash_sck -source [get_pins $mmcm_out] -divide_by 2 [get_ports flash_clk_0]

#------------------------------------------------------------------------------
# Asynchronous domains (same structure as the Caravel signoff SDC)
# This is what removes the -3.99 ns hold violations between hk_serial_clk_pre
# and hk_serial_clk_bb in the first routed report.
#
# housekeeping_spi_clk really is asynchronous. The hk_* clocks are divided from
# the core clock, so Vivado flags cutting them (TIMING-47). The cut is safe
# because of how housekeeping.v sequences them:
#   * wbbd_sck:      wbbd_addr / wbbd_data / wbbd_write change in a SETUP state
#                    and wbbd_sck rises one core-clock cycle later, falling as
#                    they next change. A full core period of setup and of hold.
#   * serial_clock:  the staging registers shift on the edge where serial_clock
#                    falls; the GPIO control blocks sample on the rising edge.
#   * serial_load:   pulses a core-clock cycle after the last serial_clock.
#   * the _bb (bit-bang) versions are register bits written by software.
# Paths inside each of these domains are still timed.
#------------------------------------------------------------------------------
set_clock_groups -asynchronous \
    -group [list $core_clk [get_clocks flash_sck]] \
    -group [get_clocks housekeeping_spi_clk] \
    -group [get_clocks hk_serial_clk_pre] \
    -group [get_clocks hk_serial_clk_bb] \
    -group [get_clocks hk_serial_load_pre] \
    -group [get_clocks hk_serial_load_bb] \
    -group [get_clocks hk_wbbd_sck]

#------------------------------------------------------------------------------
# Housekeeping SPI I/O (mprj_io[1]=SDO, [2]=SDI, [3]=CSB, [4]=SCK)
#------------------------------------------------------------------------------
set_input_delay  -clock housekeeping_spi_clk -clock_fall -max $hk_host_tco_max [get_ports {mprj_io_0[2] mprj_io_0[3]}]
set_input_delay  -clock housekeeping_spi_clk -clock_fall -min $hk_host_tco_min [get_ports {mprj_io_0[2] mprj_io_0[3]}]
set_output_delay -clock housekeeping_spi_clk -max $hk_host_tsu                 [get_ports {mprj_io_0[1]}]
set_output_delay -clock housekeeping_spi_clk -min [expr -$hk_host_th]          [get_ports {mprj_io_0[1]}]
# Unused directions of these bidirectional pads
set_false_path -from [get_ports {mprj_io_0[1]}]
set_false_path -to   [get_ports {mprj_io_0[2] mprj_io_0[3] mprj_io_0[4]}]

#------------------------------------------------------------------------------
# Generic GPIO vs core clock: mprj_io[0], mprj_io[5..37], gpio (explicit list)
#------------------------------------------------------------------------------
set_input_delay  -clock $core_clk -max $io_in_max  [get_ports {gpio_0 mprj_io_0[0] mprj_io_0[5] mprj_io_0[6] mprj_io_0[7] mprj_io_0[8] mprj_io_0[9] mprj_io_0[10] mprj_io_0[11] mprj_io_0[12] mprj_io_0[13] mprj_io_0[14] mprj_io_0[15] mprj_io_0[16] mprj_io_0[17] mprj_io_0[18] mprj_io_0[19] mprj_io_0[20] mprj_io_0[21] mprj_io_0[22] mprj_io_0[23] mprj_io_0[24] mprj_io_0[25] mprj_io_0[26] mprj_io_0[27] mprj_io_0[28] mprj_io_0[29] mprj_io_0[30] mprj_io_0[31] mprj_io_0[32] mprj_io_0[33] mprj_io_0[34] mprj_io_0[35] mprj_io_0[36] mprj_io_0[37]}]
set_input_delay  -clock $core_clk -min $io_in_min  [get_ports {gpio_0 mprj_io_0[0] mprj_io_0[5] mprj_io_0[6] mprj_io_0[7] mprj_io_0[8] mprj_io_0[9] mprj_io_0[10] mprj_io_0[11] mprj_io_0[12] mprj_io_0[13] mprj_io_0[14] mprj_io_0[15] mprj_io_0[16] mprj_io_0[17] mprj_io_0[18] mprj_io_0[19] mprj_io_0[20] mprj_io_0[21] mprj_io_0[22] mprj_io_0[23] mprj_io_0[24] mprj_io_0[25] mprj_io_0[26] mprj_io_0[27] mprj_io_0[28] mprj_io_0[29] mprj_io_0[30] mprj_io_0[31] mprj_io_0[32] mprj_io_0[33] mprj_io_0[34] mprj_io_0[35] mprj_io_0[36] mprj_io_0[37]}]
set_output_delay -clock $core_clk -max $io_out_max [get_ports {gpio_0 mprj_io_0[0] mprj_io_0[5] mprj_io_0[6] mprj_io_0[7] mprj_io_0[8] mprj_io_0[9] mprj_io_0[10] mprj_io_0[11] mprj_io_0[12] mprj_io_0[13] mprj_io_0[14] mprj_io_0[15] mprj_io_0[16] mprj_io_0[17] mprj_io_0[18] mprj_io_0[19] mprj_io_0[20] mprj_io_0[21] mprj_io_0[22] mprj_io_0[23] mprj_io_0[24] mprj_io_0[25] mprj_io_0[26] mprj_io_0[27] mprj_io_0[28] mprj_io_0[29] mprj_io_0[30] mprj_io_0[31] mprj_io_0[32] mprj_io_0[33] mprj_io_0[34] mprj_io_0[35] mprj_io_0[36] mprj_io_0[37]}]
set_output_delay -clock $core_clk -min $io_out_min [get_ports {gpio_0 mprj_io_0[0] mprj_io_0[5] mprj_io_0[6] mprj_io_0[7] mprj_io_0[8] mprj_io_0[9] mprj_io_0[10] mprj_io_0[11] mprj_io_0[12] mprj_io_0[13] mprj_io_0[14] mprj_io_0[15] mprj_io_0[16] mprj_io_0[17] mprj_io_0[18] mprj_io_0[19] mprj_io_0[20] mprj_io_0[21] mprj_io_0[22] mprj_io_0[23] mprj_io_0[24] mprj_io_0[25] mprj_io_0[26] mprj_io_0[27] mprj_io_0[28] mprj_io_0[29] mprj_io_0[30] mprj_io_0[31] mprj_io_0[32] mprj_io_0[33] mprj_io_0[34] mprj_io_0[35] mprj_io_0[36] mprj_io_0[37]}]

#------------------------------------------------------------------------------
# QSPI flash I/O vs flash_sck
# >>> VERIFY: after a run, check hold with
#     report_timing -delay_type min -to [get_ports {flash_csb_0 flash_io0_0 flash_io1_0}]
#------------------------------------------------------------------------------
set_output_delay -clock flash_sck -max [expr $flash_tsu + $flash_trace_max - $flash_trace_min] [get_ports {flash_csb_0 flash_io0_0 flash_io1_0}]
set_output_delay -clock flash_sck -min [expr $flash_trace_min - $flash_th - $flash_trace_max]  [get_ports {flash_csb_0 flash_io0_0 flash_io1_0}]
set_input_delay  -clock flash_sck -max [expr $flash_cclk_dly_max + $flash_tv_max + $flash_trace_max] [get_ports {flash_io0_0 flash_io1_0}]
set_input_delay  -clock flash_sck -min [expr $flash_cclk_dly_min + $flash_tho_min + $flash_trace_min] [get_ports {flash_io0_0 flash_io1_0}]
set_false_path -to [get_ports flash_clk_0]