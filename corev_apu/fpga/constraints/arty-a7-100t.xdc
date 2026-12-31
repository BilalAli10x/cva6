# Copyright 2026 10xEngineers
#
# Licensed under the Solderpad Hardware Licence, Version 2.0 (the "License");
# you may not use this file except in compliance with the License.
# SPDX-License-Identifier: Apache-2.0 WITH SHL-2.0
# You may obtain a copy of the License at https://solderpad.org/licenses/
#
# Original Author: Bilal Ali - 10xEngineers
#
# Digilent Arty A7-100T constraints (xc7a100tcsg324-1)
#
# Port names follow ariane_xilinx.sv / the nexys_video.xdc convention.
# Pin assignments come from:
#   - Digilent Arty-A7-100T Master XDC
#   - ibex-demo-system/data/pins_artya7.xdc (same part, same FT2232 JTAG)
#
# Ethernet is a TI DP83848J 10/100 MII PHY; pins follow the Digilent
# Arty-A7-100T master XDC / LiteX digilent_arty platform.

## Single-ended 100 MHz clock (E3), CMOS33
set_property -dict { PACKAGE_PIN E3    IOSTANDARD LVCMOS33 } [get_ports { sys_clk_i }];
create_clock -add -name sys_clk_pin -period 10.00 -waveform {0 5} [get_ports { sys_clk_i }];

## Reset button: BTN0 (D9). Arty user buttons are active HIGH (low at rest);
## the design inverts it for the MIG's active-low sys_rst. (The dedicated RESET
## button on C2 is not usable here: C2 is in bank 35, shared with the clock and
## the DDR IO bank group.)
set_property -dict { PACKAGE_PIN D9    IOSTANDARD LVCMOS33 } [get_ports { cpu_resetn }];

## JTAG: the debug TAP is in the FPGA (dmi_bscane_tap.sv, two BSCANE2),
## reached through the configuration chain of the FT2232. Its clock comes out
## of the BSCANE2, 30 MHz at most from the FT2232.
create_clock -name bscan_tck -period 33.333 [get_pins i_dmi_jtag/i_dmi_jtag_tap/i_tap_dtmcs/TCK]
# It only meets the core clock in the CDC of dmi_jtag.
set_max_delay -datapath_only -from [get_clocks bscan_tck] -to [get_clocks clk_out1_xlnx_clk_gen] 20.000
set_max_delay -datapath_only -from [get_clocks clk_out1_xlnx_clk_gen] -to [get_clocks bscan_tck] 20.000

## LEDs (H5, J5, T9, T10) + RGB LEDs spare
set_property -dict { PACKAGE_PIN H5    IOSTANDARD LVCMOS33 } [get_ports { led[0] }];
set_property -dict { PACKAGE_PIN J5    IOSTANDARD LVCMOS33 } [get_ports { led[1] }];
set_property -dict { PACKAGE_PIN T9    IOSTANDARD LVCMOS33 } [get_ports { led[2] }];
set_property -dict { PACKAGE_PIN T10   IOSTANDARD LVCMOS33 } [get_ports { led[3] }];

## Switches (A8, C11, C10, A10)
set_property -dict { PACKAGE_PIN A8    IOSTANDARD LVCMOS33 } [get_ports { sw[0] }];
set_property -dict { PACKAGE_PIN C11   IOSTANDARD LVCMOS33 } [get_ports { sw[1] }];
set_property -dict { PACKAGE_PIN C10   IOSTANDARD LVCMOS33 } [get_ports { sw[2] }];
set_property -dict { PACKAGE_PIN A10   IOSTANDARD LVCMOS33 } [get_ports { sw[3] }];

## USB-UART (FT2232H channel B): D10 uart_rxd_out (FPGA tx), A9 uart_txd_in (FPGA rx)
set_property -dict { PACKAGE_PIN D10   IOSTANDARD LVCMOS33 } [get_ports { tx }];
set_property -dict { PACKAGE_PIN A9    IOSTANDARD LVCMOS33 } [get_ports { rx }];

## Ethernet MII (TI DP83848J)
set_property -dict { PACKAGE_PIN G18   IOSTANDARD LVCMOS33 } [get_ports { eth_ref_clk }];
set_property -dict { PACKAGE_PIN H16   IOSTANDARD LVCMOS33 } [get_ports { eth_txck }];
set_property -dict { PACKAGE_PIN F15   IOSTANDARD LVCMOS33 } [get_ports { eth_rxck }];
set_property -dict { PACKAGE_PIN C16   IOSTANDARD LVCMOS33 } [get_ports { eth_rst_n }];
set_property -dict { PACKAGE_PIN K13   IOSTANDARD LVCMOS33 } [get_ports { eth_mdio }];
set_property -dict { PACKAGE_PIN F16   IOSTANDARD LVCMOS33 } [get_ports { eth_mdc }];
set_property -dict { PACKAGE_PIN G16   IOSTANDARD LVCMOS33 } [get_ports { eth_rxctl }];
set_property -dict { PACKAGE_PIN C17   IOSTANDARD LVCMOS33 } [get_ports { eth_rxer }];
set_property -dict { PACKAGE_PIN D18   IOSTANDARD LVCMOS33 } [get_ports { eth_rxd[0] }];
set_property -dict { PACKAGE_PIN E17   IOSTANDARD LVCMOS33 } [get_ports { eth_rxd[1] }];
set_property -dict { PACKAGE_PIN E18   IOSTANDARD LVCMOS33 } [get_ports { eth_rxd[2] }];
set_property -dict { PACKAGE_PIN G17   IOSTANDARD LVCMOS33 } [get_ports { eth_rxd[3] }];
set_property -dict { PACKAGE_PIN H15   IOSTANDARD LVCMOS33 } [get_ports { eth_txctl }];
set_property -dict { PACKAGE_PIN H14   IOSTANDARD LVCMOS33 } [get_ports { eth_txd[0] }];
set_property -dict { PACKAGE_PIN J14   IOSTANDARD LVCMOS33 } [get_ports { eth_txd[1] }];
set_property -dict { PACKAGE_PIN J13   IOSTANDARD LVCMOS33 } [get_ports { eth_txd[2] }];
set_property -dict { PACKAGE_PIN H17   IOSTANDARD LVCMOS33 } [get_ports { eth_txd[3] }];

set_property PULLUP true [get_ports { eth_mdio }];

# MII TX/RX clocks are supplied by the PHY (25 MHz).
create_clock -add -name eth_txck -period 40.000 [get_ports { eth_txck }];
create_clock -add -name eth_rxck -period 40.000 [get_ports { eth_rxck }];
# Both cross into the SoC clock only through the MAC's async FIFOs.
set_clock_groups -asynchronous -group [get_clocks eth_rxck]
set_clock_groups -asynchronous -group [get_clocks eth_txck]

# DP83848J @100 Mb/s: RXD/RX_DV/RX_ER valid 10..30 ns after RX_CLK rises;
# TXD/TX_EN need 10 ns setup / 0 ns hold to TX_CLK.
set_input_delay  -clock eth_rxck -max 30.000 [get_ports { eth_rxd[*] eth_rxctl eth_rxer }]
set_input_delay  -clock eth_rxck -min 10.000 [get_ports { eth_rxd[*] eth_rxctl eth_rxer }]
set_output_delay -clock eth_txck -max 10.000 [get_ports { eth_txd[*] eth_txctl }]
set_output_delay -clock eth_txck -min  0.000 [get_ports { eth_txd[*] eth_txctl }]

## DDR3: all DDR3 pin locations come from the MIG project (mig_arty_a7_100t.prj)

## Ports of the common part of ariane_xilinx without a function on the Arty
## (trace, external JTAG) and the SD card SPI, on Pmod pins: unconstrained,
## the placer would put them in the 1.35 V DDR3 banks.
set_property -dict { PACKAGE_PIN G13 IOSTANDARD LVCMOS33 } [get_ports { prog_d[0] }];
set_property -dict { PACKAGE_PIN B11 IOSTANDARD LVCMOS33 } [get_ports { prog_d[1] }];
set_property -dict { PACKAGE_PIN A11 IOSTANDARD LVCMOS33 } [get_ports { prog_d[2] }];
set_property -dict { PACKAGE_PIN D12 IOSTANDARD LVCMOS33 } [get_ports { prog_d[3] }];
set_property -dict { PACKAGE_PIN D13 IOSTANDARD LVCMOS33 } [get_ports { prog_d[4] }];
set_property -dict { PACKAGE_PIN B18 IOSTANDARD LVCMOS33 } [get_ports { prog_d[5] }];
set_property -dict { PACKAGE_PIN A18 IOSTANDARD LVCMOS33 } [get_ports { prog_d[6] }];
set_property -dict { PACKAGE_PIN K16 IOSTANDARD LVCMOS33 } [get_ports { prog_d[7] }];
set_property -dict { PACKAGE_PIN E15 IOSTANDARD LVCMOS33 } [get_ports { prog_clko }];
set_property -dict { PACKAGE_PIN E16 IOSTANDARD LVCMOS33 } [get_ports { prog_rxen }];
set_property -dict { PACKAGE_PIN D15 IOSTANDARD LVCMOS33 } [get_ports { prog_txen }];
set_property -dict { PACKAGE_PIN C15 IOSTANDARD LVCMOS33 } [get_ports { prog_spien }];
set_property -dict { PACKAGE_PIN J17 IOSTANDARD LVCMOS33 } [get_ports { prog_rdn }];
set_property -dict { PACKAGE_PIN J18 IOSTANDARD LVCMOS33 } [get_ports { prog_wrn }];
set_property -dict { PACKAGE_PIN K15 IOSTANDARD LVCMOS33 } [get_ports { prog_oen }];
set_property -dict { PACKAGE_PIN J15 IOSTANDARD LVCMOS33 } [get_ports { prog_siwun }];
set_property -dict { PACKAGE_PIN U12 IOSTANDARD LVCMOS33 } [get_ports { spi_clk_o }];
set_property -dict { PACKAGE_PIN V12 IOSTANDARD LVCMOS33 } [get_ports { spi_mosi }];
set_property -dict { PACKAGE_PIN V10 IOSTANDARD LVCMOS33 } [get_ports { spi_ss }];
set_property -dict { PACKAGE_PIN V11 IOSTANDARD LVCMOS33 } [get_ports { spi_miso }];
set_property -dict { PACKAGE_PIN U14 IOSTANDARD LVCMOS33 } [get_ports { tdo }];
set_property -dict { PACKAGE_PIN V14 IOSTANDARD LVCMOS33 } [get_ports { tck }];
set_property -dict { PACKAGE_PIN T13 IOSTANDARD LVCMOS33 } [get_ports { tms }];
set_property -dict { PACKAGE_PIN U13 IOSTANDARD LVCMOS33 } [get_ports { tdi }];

## MIG ui_clk reset fans out into the SoC clock domain (same as Genesys2).
set_false_path -from [get_pins i_ddr/u_xlnx_mig_7_ddr3_mig/u_ddr3_infrastructure/rstdiv0_sync_r1_reg_rep/C]

## Configuration: 3.3 V bank 0, QSPI x4
set_property CFGBVS VCCO [current_design]
set_property CONFIG_VOLTAGE 3.3 [current_design]
set_property BITSTREAM.CONFIG.SPI_BUSWIDTH 4 [current_design]
