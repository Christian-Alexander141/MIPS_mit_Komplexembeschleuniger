## =============================================================================
## soc_top.xdc: Pinbelegung des MIPS-SoC auf dem Digilent Arty S7-50 (xc7s50csga324-1)
## Erstellt von Claude (KI) am 20.12.2026 auf Wunsch des Autors.
## Pins und IOSTANDARD wie im Arty-S7-Master-XDC von Digilent.
## =============================================================================

## Takt: 12 MHz Oszillator
set_property -dict { PACKAGE_PIN F14 IOSTANDARD LVCMOS33 } [get_ports { clk }];
create_clock -add -name sys_clk_pin -period 83.333 -waveform {0 41.667} [get_ports { clk }];

## Reset: Taster BTN0 (gedrückt = 1)
set_property -dict { PACKAGE_PIN G15 IOSTANDARD LVCMOS33 } [get_ports { rst }];

## USB-UART (FTDI): Namen aus Sicht des FPGA
## Master-XDC: uart_txd_in  = V12 (PC sendet, FPGA empfängt)
##             uart_rxd_out = R12 (FPGA sendet, PC empfängt)
set_property -dict { PACKAGE_PIN V12 IOSTANDARD LVCMOS33 } [get_ports { uart_rx }];
set_property -dict { PACKAGE_PIN R12 IOSTANDARD LVCMOS33 } [get_ports { uart_tx }];

## Konfiguration (Bank 0 mit 3,3 V, wie im Master-XDC)
set_property CONFIG_VOLTAGE 3.3 [current_design];
set_property CFGBVS VCCO [current_design];
