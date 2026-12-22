# 12 MHz system clock
set_property PACKAGE_PIN F14 [get_ports clk]
set_property IOSTANDARD LVCMOS33 [get_ports clk]
create_clock -name sys_clk -period 83.333 [get_ports clk]

# PASS LED
set_property PACKAGE_PIN E18 [get_ports pass_led]
set_property IOSTANDARD LVCMOS33 [get_ports pass_led]

# FAIL LED
set_property PACKAGE_PIN F13 [get_ports fail_led]
set_property IOSTANDARD LVCMOS33 [get_ports fail_led]

# Board configuration properties
set_property CONFIG_VOLTAGE 3.3 [current_design]
set_property CFGBVS VCCO [current_design]
set_property INTERNAL_VREF 0.675 [get_iobanks 34]
