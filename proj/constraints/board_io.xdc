###############################################################################
# 300 MHz board system clock
###############################################################################
set_property PACKAGE_PIN AW14 [get_ports sys_clk_p]
set_property IOSTANDARD DIFF_SSTL18_I [get_ports sys_clk_p]
set_property IOSTANDARD DIFF_SSTL18_I [get_ports sys_clk_n]
create_clock -name sys_clk_300m -period 3.333 [get_ports sys_clk_p]

###############################################################################
# USB-UART
###############################################################################
set_property PACKAGE_PIN BF12 [get_ports fdt_uart_rxd]
set_property PACKAGE_PIN BD9 [get_ports fdt_uart_txd]
set_property IOSTANDARD LVCMOS18 [get_ports fdt_uart_rxd]
set_property IOSTANDARD LVCMOS18 [get_ports fdt_uart_txd]
set_property SLEW FAST [get_ports fdt_uart_txd]

###############################################################################
# BTN2 system reset, active low
###############################################################################
set_property PACKAGE_PIN BB7 [get_ports sys_rst_n]
set_property IOSTANDARD LVCMOS18 [get_ports sys_rst_n]
set_false_path -from [get_ports sys_rst_n]

