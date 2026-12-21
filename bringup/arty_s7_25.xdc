# 12 MHz system clock
set_property PACKAGE_PIN F14 [get_ports clk]
set_property IOSTANDARD LVCMOS33 [get_ports clk]

create_clock -name sys_clk -period 83.333 [get_ports clk]

# First green user LED
set_property PACKAGE_PIN E18 [get_ports led]
set_property IOSTANDARD LVCMOS33 [get_ports led]