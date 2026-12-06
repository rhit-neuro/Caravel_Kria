# Kria block design. Sourced by caravel_generate.tcl (target(bd)); the .bd and
# everything generated from it land in vivado/project/ and are never committed.
#
# The Zynq PS is only here to supply what the Nexys board supplied directly:
#   pl_clk0 (100 MHz)  -> caravel clock100
#   EMIO GPIO bit 0    -> caravel FPGA_rst (active high, same as the Nexys button)
# EMIO GPIO 0 is PS GPIO pin 78. It powers up low, so Caravel runs until the PS
# drives it high.
#
# Display / Transistors (7-segment) are left unconnected on purpose.

create_bd_design caravel_kria

set bd_ps [create_bd_cell -type ip -vlnv xilinx.com:ip:zynq_ultra_ps_e zynq_ultra_ps_e_0]
apply_bd_automation -rule xilinx.com:bd_rule:zynq_ultra_ps_e \
    -config {apply_board_preset 1} $bd_ps

# Board preset, minus the PS-PL interfaces this design does not use, plus EMIO GPIO.
set_property -dict [list \
    CONFIG.PSU__USE__M_AXI_GP0 0 \
    CONFIG.PSU__USE__M_AXI_GP1 0 \
    CONFIG.PSU__USE__IRQ0 0 \
    CONFIG.PSU__FPGA_PL1_ENABLE 0 \
    CONFIG.PSU__GPIO_EMIO__PERIPHERAL__ENABLE 1 \
    CONFIG.PSU__GPIO_EMIO__PERIPHERAL__IO 1 \
] $bd_ps

set bd_caravel [create_bd_cell -type module -reference caravel caravel_0]

connect_bd_net [get_bd_pins $bd_ps/pl_clk0]     [get_bd_pins $bd_caravel/clock100]
connect_bd_net [get_bd_pins $bd_ps/emio_gpio_o] [get_bd_pins $bd_caravel/FPGA_rst]

# Top-level ports. The constraints use these names (<caravel port>_0).
foreach bd_pin {mprj_io gpio flash_csb flash_clk flash_io0 flash_io1} {
    make_bd_pins_external -name ${bd_pin}_0 [get_bd_pins $bd_caravel/$bd_pin]
}

validate_bd_design
save_bd_design
