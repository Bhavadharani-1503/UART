## 100 MHz System Clock (Bank 13 - 3.3V)
set_property PACKAGE_PIN Y9 [get_ports clk]
set_property IOSTANDARD LVCMOS33 [get_ports clk]
create_clock -period 10.000 -name sys_clk_pin -waveform {0.000 5.000} [get_ports clk]

## Pushbuttons (Bank 34 - 1.8V)
set_property PACKAGE_PIN P16 [get_ports reset]
set_property IOSTANDARD LVCMOS18 [get_ports reset]

set_property PACKAGE_PIN T18 [get_ports tx_start]
set_property IOSTANDARD LVCMOS18 [get_ports tx_start]

## 8 Slide Switches -> tx_data[7:0] (Bank 35 - 1.8V)
set_property PACKAGE_PIN F22 [get_ports {tx_data[0]}]
set_property PACKAGE_PIN G22 [get_ports {tx_data[1]}]
set_property PACKAGE_PIN H22 [get_ports {tx_data[2]}]
set_property PACKAGE_PIN F21 [get_ports {tx_data[3]}]
set_property PACKAGE_PIN H19 [get_ports {tx_data[4]}]
set_property PACKAGE_PIN H18 [get_ports {tx_data[5]}]
set_property PACKAGE_PIN H17 [get_ports {tx_data[6]}]
set_property PACKAGE_PIN M15 [get_ports {tx_data[7]}]
set_property IOSTANDARD LVCMOS18 [get_ports {tx_data[*]}]

## 8 LEDs -> rx_data[7:0] (Bank 33 - 3.3V)
set_property PACKAGE_PIN T22 [get_ports {rx_data[0]}]
set_property PACKAGE_PIN T21 [get_ports {rx_data[1]}]
set_property PACKAGE_PIN U22 [get_ports {rx_data[2]}]
set_property PACKAGE_PIN U21 [get_ports {rx_data[3]}]
set_property PACKAGE_PIN V22 [get_ports {rx_data[4]}]
set_property PACKAGE_PIN W22 [get_ports {rx_data[5]}]
set_property PACKAGE_PIN U19 [get_ports {rx_data[6]}]
set_property PACKAGE_PIN U14 [get_ports {rx_data[7]}]
set_property IOSTANDARD LVCMOS33 [get_ports {rx_data[*]}]

## PMOD JA -> UART TX/RX & Status Signals (Bank 33 - 3.3V)
## Jumper JA1 (tx) to JA2 (rx) on the ZedBoard for hardware loopback
set_property PACKAGE_PIN Y11  [get_ports tx]
set_property PACKAGE_PIN AA11 [get_ports rx]
set_property PACKAGE_PIN Y10  [get_ports tx_busy]
set_property PACKAGE_PIN AA9  [get_ports tx_done]
set_property PACKAGE_PIN AB11 [get_ports rx_done]
set_property PACKAGE_PIN AB10 [get_ports parity_error]
set_property IOSTANDARD LVCMOS33 [get_ports {tx rx tx_busy tx_done rx_done parity_error}]
