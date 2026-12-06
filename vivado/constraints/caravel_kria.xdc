#==============================================================================
# caravel_kria.xdc  --  Kria KR260 (K26 SOM) PIN constraints for caravel_kria_wrapper
#
# What changed vs. the Nexys A7 file
#   * Port names come from the block-design wrapper, so every top-level port
#     has a _0 suffix: mprj_io_0[n], gpio_0, flash_*_0.
#   * clock100 / FPGA_rst / Display / Transistors are not top-level ports any
#     more: clock is PS pl_clk0, reset is PS EMIO GPIO 0, and the 7-segment
#     outputs are not used on the Kria (left unconnected in the block design).
#   * No STARTUPE2 on UltraScale+ (and the PL has no flash of its own on the
#     KR260): flash_clk_0 is an ordinary output pin and the QSPI flash has to
#     be an external module on a Pmod.
#   * All used I/O sits on the four KR260 Pmod connectors (3.3 V, banks 45/43).
#     Unused mprj_io bits are parked on the Raspberry Pi header.
#
# Pmod naming: "IO0..IO7" is the bit index of pmodN_gpio in the AMD KR260
# carrier board files (the package pins below were checked against those).
# It is NOT the 12-pin connector pin number -- confirm the IO->pin mapping in
# the KR260 user guide / carrier schematic before wiring anything.
#==============================================================================

#==============================================================================
# Pin assignments -- KR260 Pmod connectors, all LVCMOS33
#
# Pmod1 / Pmod2 -> bank 45,  Pmod3 / Pmod4 -> bank 43
# FPGA pins per Pmod (IO0..IO7):
#   Pmod1: H12  E10  D10  C11  | B10  E12  D11  B11
#   Pmod2: J11  J10  K13  K12  | H11  G10  F12  F11
#   Pmod3: AE12 AF12 AG10 AH10 | AF11 AG11 AH12 AH11
#   Pmod4: AC12 AD12 AE10 AF10 | AD11 AD10 AA11 AA10
#==============================================================================

#--- Pmod1: housekeeping SPI + JTAG + UART (same order as Nexys Pmod JA 1-4, 7-9)
set_property -dict { PACKAGE_PIN H12  IOSTANDARD LVCMOS33 } [get_ports { mprj_io_0[1] }]; # SDO       (Pmod1 IO0)
set_property -dict { PACKAGE_PIN E10  IOSTANDARD LVCMOS33 } [get_ports { mprj_io_0[2] }]; # SDI       (Pmod1 IO1)
set_property -dict { PACKAGE_PIN D10  IOSTANDARD LVCMOS33 } [get_ports { mprj_io_0[3] }]; # CSB       (Pmod1 IO2)
set_property -dict { PACKAGE_PIN C11  IOSTANDARD LVCMOS33 } [get_ports { mprj_io_0[4] }]; # SCK       (Pmod1 IO3)
set_property -dict { PACKAGE_PIN B10  IOSTANDARD LVCMOS33 } [get_ports { mprj_io_0[0] }]; # JTAG      (Pmod1 IO4)
set_property -dict { PACKAGE_PIN E12  IOSTANDARD LVCMOS33 } [get_ports { mprj_io_0[5] }]; # ser_rx    (Pmod1 IO5)
set_property -dict { PACKAGE_PIN D11  IOSTANDARD LVCMOS33 } [get_ports { mprj_io_0[6] }]; # ser_tx    (Pmod1 IO6)
set_property -dict { PACKAGE_PIN B11  IOSTANDARD LVCMOS33 } [get_ports { gpio_0       }]; # mgmt gpio (Pmod1 IO7) -- was LED0 on the Nexys; move to an LED module if you like
# Note: SCK (C11) is not a clock-capable pin, same as G17 on the Nexys. If the
# placer complains about the housekeeping clock route, swap SCK onto one of the
# HDGC pins (E10 / D10 / E12 / D11).

#--- Pmod2: SD card over SPI (Pmod "SPI" order: CS, MOSI, MISO, SCK, then CD)
set_property -dict { PACKAGE_PIN J11  IOSTANDARD LVCMOS33 } [get_ports { mprj_io_0[25] }]; # sd_dat[3] / CS      (Pmod2 IO0)
set_property -dict { PACKAGE_PIN J10  IOSTANDARD LVCMOS33 } [get_ports { mprj_io_0[27] }]; # sd_cmd   / MOSI     (Pmod2 IO1)
set_property -dict { PACKAGE_PIN K13  IOSTANDARD LVCMOS33 } [get_ports { mprj_io_0[28] }]; # sd_dat[0]/ MISO     (Pmod2 IO2)
set_property -dict { PACKAGE_PIN K12  IOSTANDARD LVCMOS33 } [get_ports { mprj_io_0[26] }]; # sd_sck              (Pmod2 IO3)
set_property -dict { PACKAGE_PIN H11  IOSTANDARD LVCMOS33 } [get_ports { mprj_io_0[29] }]; # sd_cd               (Pmod2 IO4)

#--- Pmod3: CPU SPI (Nexys Pmod JD, mprj_io[32..35])
set_property -dict { PACKAGE_PIN AE12 IOSTANDARD LVCMOS33 } [get_ports { mprj_io_0[32] }]; # spi_sck          (Pmod3 IO0)
set_property -dict { PACKAGE_PIN AF12 IOSTANDARD LVCMOS33 } [get_ports { mprj_io_0[33] }]; # spi_csb          (Pmod3 IO1)
set_property -dict { PACKAGE_PIN AG10 IOSTANDARD LVCMOS33 } [get_ports { mprj_io_0[34] }]; # spi_sdi (poci)   (Pmod3 IO2)
set_property -dict { PACKAGE_PIN AH10 IOSTANDARD LVCMOS33 } [get_ports { mprj_io_0[35] }]; # spi_sdo (pico)   (Pmod3 IO3)

#--- Pmod4: external QSPI flash module (the Nexys used its on-board flash)
# Order is CS, DQ0, DQ1, SCK on IO0-3 with DQ2/DQ3 below, which is how Pmod
# QSPI flash modules are typically laid out -- check your module's pinout.
# flash_io2/io3 are mprj_io[36]/[37] in Caravel. If the module has WP#/HOLD#
# pins they must idle high when the design doesn't drive them.
set_property -dict { PACKAGE_PIN AC12 IOSTANDARD LVCMOS33 } [get_ports { flash_csb_0    }]; # CS         (Pmod4 IO0)
set_property -dict { PACKAGE_PIN AD12 IOSTANDARD LVCMOS33 } [get_ports { flash_io0_0    }]; # DQ0 / MOSI (Pmod4 IO1)
set_property -dict { PACKAGE_PIN AE10 IOSTANDARD LVCMOS33 } [get_ports { flash_io1_0    }]; # DQ1 / MISO (Pmod4 IO2)
set_property -dict { PACKAGE_PIN AF10 IOSTANDARD LVCMOS33 } [get_ports { flash_clk_0    }]; # SCK        (Pmod4 IO3)
set_property -dict { PACKAGE_PIN AD11 IOSTANDARD LVCMOS33 } [get_ports { mprj_io_0[36] }]; # flash_io2  (Pmod4 IO4)
set_property -dict { PACKAGE_PIN AD10 IOSTANDARD LVCMOS33 } [get_ports { mprj_io_0[37] }]; # flash_io3  (Pmod4 IO5)

#--- Caravel pins with no on-board KR260 equivalent, put on spare Pmod pins.
# mprj_io[7] is the management irq input. mprj_io[8..11] are the user-flash
# pass-through (csb / sck / io0 / io1) that lets the housekeeping SPI reach a
# flash chip while the CPU is in reset. They were unconstrained on the Nexys.
set_property -dict { PACKAGE_PIN G10  IOSTANDARD LVCMOS33 } [get_ports { mprj_io_0[7]  }]; # irq             (Pmod2 IO5)
set_property -dict { PACKAGE_PIN AF11 IOSTANDARD LVCMOS33 } [get_ports { mprj_io_0[8]  }]; # user_flash_csb  (Pmod3 IO4)
set_property -dict { PACKAGE_PIN AG11 IOSTANDARD LVCMOS33 } [get_ports { mprj_io_0[10] }]; # user_flash_io0  (Pmod3 IO5)
set_property -dict { PACKAGE_PIN AH12 IOSTANDARD LVCMOS33 } [get_ports { mprj_io_0[11] }]; # user_flash_io1  (Pmod3 IO6)
set_property -dict { PACKAGE_PIN AH11 IOSTANDARD LVCMOS33 } [get_ports { mprj_io_0[9]  }]; # user_flash_sck  (Pmod3 IO7)
# Still spare: Pmod2 IO6/IO7 (F12, F11) and Pmod4 IO6/IO7 (AA11, AA10).

#--- Unused mprj_io bits ([12..24], [30], [31]), parked on the Raspberry Pi header.
# Every port needs a LOC and an IOSTANDARD or write_bitstream stops on
# UCIO-1 / NSTD-1, and unplaced ports would be auto-placed on arbitrary SOM pins.
# These are SOM240_2 pins D52..D58 / C54..C60 / B52..B54. The board files do not
# describe the RPi header, so check the header pin numbers in the KR260
# schematic before connecting anything to them.
set_property -dict { PACKAGE_PIN AD15 IOSTANDARD LVCMOS33 } [get_ports { mprj_io_0[12] }];
set_property -dict { PACKAGE_PIN AD14 IOSTANDARD LVCMOS33 } [get_ports { mprj_io_0[13] }];
set_property -dict { PACKAGE_PIN AE15 IOSTANDARD LVCMOS33 } [get_ports { mprj_io_0[14] }];
set_property -dict { PACKAGE_PIN AE14 IOSTANDARD LVCMOS33 } [get_ports { mprj_io_0[15] }];
set_property -dict { PACKAGE_PIN AG14 IOSTANDARD LVCMOS33 } [get_ports { mprj_io_0[16] }];
set_property -dict { PACKAGE_PIN AH14 IOSTANDARD LVCMOS33 } [get_ports { mprj_io_0[17] }];
set_property -dict { PACKAGE_PIN AG13 IOSTANDARD LVCMOS33 } [get_ports { mprj_io_0[18] }];
set_property -dict { PACKAGE_PIN AH13 IOSTANDARD LVCMOS33 } [get_ports { mprj_io_0[19] }];
set_property -dict { PACKAGE_PIN AC14 IOSTANDARD LVCMOS33 } [get_ports { mprj_io_0[20] }];
set_property -dict { PACKAGE_PIN AC13 IOSTANDARD LVCMOS33 } [get_ports { mprj_io_0[21] }];
set_property -dict { PACKAGE_PIN AE13 IOSTANDARD LVCMOS33 } [get_ports { mprj_io_0[22] }];
set_property -dict { PACKAGE_PIN AF13 IOSTANDARD LVCMOS33 } [get_ports { mprj_io_0[23] }];
set_property -dict { PACKAGE_PIN AA13 IOSTANDARD LVCMOS33 } [get_ports { mprj_io_0[24] }];
set_property -dict { PACKAGE_PIN AB13 IOSTANDARD LVCMOS33 } [get_ports { mprj_io_0[30] }];
set_property -dict { PACKAGE_PIN W14  IOSTANDARD LVCMOS33 } [get_ports { mprj_io_0[31] }];
