# 12 MHz oscillator
set_property PACKAGE_PIN F14 [get_ports clk]
set_property IOSTANDARD LVCMOS33 [get_ports clk]
create_clock -name sys_clk -period 83.333 [get_ports clk]

# FPGA UART transmit
set_property PACKAGE_PIN R12 [get_ports uart_tx]
set_property IOSTANDARD LVCMOS33 [get_ports uart_tx]

# FPGA UART receive
set_property PACKAGE_PIN V12 [get_ports uart_rx]
set_property IOSTANDARD LVCMOS33 [get_ports uart_rx]

# Error LED
set_property PACKAGE_PIN E18 [get_ports error_led]
set_property IOSTANDARD LVCMOS33 [get_ports error_led]

# Board configuration
set_property CONFIG_VOLTAGE 3.3 [current_design]
set_property CFGBVS VCCO [current_design]
set_property INTERNAL_VREF 0.675 [get_iobanks 34]
