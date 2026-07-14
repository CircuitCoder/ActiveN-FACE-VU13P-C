set script_dir [file dirname [file normalize [info script]]]
if {![namespace exists ::active_n_fpga]} {
    source [file join $script_dir project_config.tcl]
}

proc active_n_require_ip {vlnv} {
    if {[llength [get_ipdefs -all -quiet $vlnv]] == 0} {
        error "Required Vivado IP is not available: $vlnv"
    }
}

proc active_n_create_ddr4 {name memory_part} {
    set cell [create_bd_cell -type ip -vlnv xilinx.com:ip:ddr4:2.2 $name]
    set_property -dict [list \
        CONFIG.C0.DDR4_AxiSelection {true} \
        CONFIG.C0.DDR4_AxiAddressWidth {33} \
        CONFIG.C0.DDR4_AxiDataWidth {512} \
        CONFIG.C0.DDR4_AxiIDWidth {8} \
        CONFIG.C0.DDR4_CLKFBOUT_MULT {5} \
        CONFIG.C0.DDR4_CLKOUT0_DIVIDE {5} \
        CONFIG.C0.DDR4_CasLatency {17} \
        CONFIG.C0.DDR4_CasWriteLatency {12} \
        CONFIG.C0.DDR4_CustomParts {no_file_loaded} \
        CONFIG.C0.DDR4_DataWidth {64} \
        CONFIG.C0.DDR4_InputClockPeriod {3331} \
        CONFIG.C0.DDR4_MemoryPart $memory_part \
        CONFIG.C0.DDR4_MemoryType {SODIMMs} \
        CONFIG.C0.DDR4_TimePeriod {833} \
        CONFIG.C0.DDR4_isCustom {false} \
    ] $cell
    return $cell
}

proc active_n_connect_optional {source_pin sink_paths} {
    set source [get_bd_pins $source_pin]
    foreach sink_path $sink_paths {
        set sink [get_bd_pins -quiet $sink_path]
        if {[llength $sink] != 0} {
            connect_bd_net $source $sink
        }
    }
}

foreach ip {
    xilinx.com:ip:axi_clock_converter:2.1
    xilinx.com:ip:axi_dwidth_converter:2.1
    xilinx.com:ip:axi_quad_spi:3.2
    xilinx.com:ip:axi_uartlite:2.0
    xilinx.com:ip:clk_wiz:6.0
    xilinx.com:ip:ddr4:2.2
    xilinx.com:ip:proc_sys_reset:5.0
    xilinx.com:ip:smartconnect:1.0
    xilinx.com:ip:util_reduced_logic:2.0
    xilinx.com:ip:util_vector_logic:2.0
    xilinx.com:ip:xlconcat:2.1
    xilinx.com:ip:xlconstant:1.1
} {
    active_n_require_ip $ip
}

set design_name $::active_n_fpga::design_name
if {[llength [get_bd_designs -quiet $design_name]] != 0 ||
    [llength [get_files -quiet */${design_name}.bd]] != 0} {
    error "Block design already exists: $design_name"
}

create_bd_design $design_name
current_bd_design $design_name

set ddr4_rtl_0 [create_bd_intf_port -mode Master \
    -vlnv xilinx.com:interface:ddr4_rtl:1.0 ddr4_rtl_0]
set ddr4_rtl_1 [create_bd_intf_port -mode Master \
    -vlnv xilinx.com:interface:ddr4_rtl:1.0 ddr4_rtl_1]

set diff_clock_rtl_0 [create_bd_intf_port -mode Slave \
    -vlnv xilinx.com:interface:diff_clock_rtl:1.0 diff_clock_rtl_0]
set diff_clock_rtl_1 [create_bd_intf_port -mode Slave \
    -vlnv xilinx.com:interface:diff_clock_rtl:1.0 diff_clock_rtl_1]
set_property CONFIG.FREQ_HZ $::active_n_fpga::board_clock_hz $diff_clock_rtl_0
set_property CONFIG.FREQ_HZ $::active_n_fpga::board_clock_hz $diff_clock_rtl_1

set sys_clk_p [create_bd_port -dir I -type clk \
    -freq_hz $::active_n_fpga::board_clock_hz sys_clk_p]
set sys_clk_n [create_bd_port -dir I sys_clk_n]

set sys_rst_n [create_bd_port -dir I -type rst sys_rst_n]
set_property CONFIG.POLARITY ACTIVE_LOW $sys_rst_n

set fdt_uart_rxd [create_bd_port -dir I fdt_uart_rxd]
set fdt_uart_txd [create_bd_port -dir O fdt_uart_txd]

set clk_wiz_0 [create_bd_cell -type ip \
    -vlnv xilinx.com:ip:clk_wiz:6.0 clk_wiz_0]
set_property -dict [list \
    CONFIG.CLKOUT1_REQUESTED_OUT_FREQ {100.000} \
    CONFIG.PRIMITIVE {MMCM} \
    CONFIG.PRIM_IN_FREQ {300.000} \
    CONFIG.PRIM_SOURCE {Differential_clock_capable_pin} \
    CONFIG.RESET_TYPE {ACTIVE_HIGH} \
    CONFIG.USE_LOCKED {true} \
    CONFIG.USE_RESET {true} \
] $clk_wiz_0

set reset_inverter [create_bd_cell -type ip \
    -vlnv xilinx.com:ip:util_vector_logic:2.0 reset_inverter]
set_property -dict [list \
    CONFIG.C_OPERATION {not} \
    CONFIG.C_SIZE {1} \
] $reset_inverter

set lock_concat [create_bd_cell -type ip \
    -vlnv xilinx.com:ip:xlconcat:2.1 lock_concat]
set_property CONFIG.NUM_PORTS {3} $lock_concat

set all_locks [create_bd_cell -type ip \
    -vlnv xilinx.com:ip:util_reduced_logic:2.0 all_locks]
set_property -dict [list \
    CONFIG.C_OPERATION {and} \
    CONFIG.C_SIZE {3} \
] $all_locks

set const_zero [create_bd_cell -type ip \
    -vlnv xilinx.com:ip:xlconstant:1.1 const_zero]
set_property -dict [list \
    CONFIG.CONST_VAL {0} \
    CONFIG.CONST_WIDTH {1} \
] $const_zero

set const_one [create_bd_cell -type ip \
    -vlnv xilinx.com:ip:xlconstant:1.1 const_one]
set_property -dict [list \
    CONFIG.CONST_VAL {1} \
    CONFIG.CONST_WIDTH {1} \
] $const_one

set ddr4_0 [active_n_create_ddr4 ddr4_0 \
    $::active_n_fpga::ddr_memory_part]
set ddr4_1 [active_n_create_ddr4 ddr4_1 \
    $::active_n_fpga::ddr_memory_part]

set rst_system_100m [create_bd_cell -type ip \
    -vlnv xilinx.com:ip:proc_sys_reset:5.0 rst_system_100m]
set rst_ddr4_0 [create_bd_cell -type ip \
    -vlnv xilinx.com:ip:proc_sys_reset:5.0 rst_ddr4_0]
set rst_ddr4_1 [create_bd_cell -type ip \
    -vlnv xilinx.com:ip:proc_sys_reset:5.0 rst_ddr4_1]

set active_n_compute_0 [create_bd_cell -type module \
    -reference active_n_compute active_n_compute_0]
set_property -dict [list \
    CONFIG.FLASH_PHYS_OFFSET $::active_n_fpga::flash_physical_offset \
    CONFIG.FLASH_WINDOW_SIZE $::active_n_fpga::flash_window_size \
] $active_n_compute_0

set ddr0_dwidth [create_bd_cell -type ip \
    -vlnv xilinx.com:ip:axi_dwidth_converter:2.1 ddr0_dwidth]
set ddr1_dwidth [create_bd_cell -type ip \
    -vlnv xilinx.com:ip:axi_dwidth_converter:2.1 ddr1_dwidth]
foreach cell [list $ddr0_dwidth $ddr1_dwidth] {
    set_property -dict [list \
        CONFIG.ACLK_ASYNC {0} \
        CONFIG.ADDR_WIDTH {33} \
        CONFIG.FIFO_MODE {0} \
        CONFIG.MI_DATA_WIDTH {512} \
        CONFIG.SI_DATA_WIDTH {256} \
        CONFIG.SI_ID_WIDTH {8} \
    ] $cell
}

set ddr0_clock_converter [create_bd_cell -type ip \
    -vlnv xilinx.com:ip:axi_clock_converter:2.1 ddr0_clock_converter]
set ddr1_clock_converter [create_bd_cell -type ip \
    -vlnv xilinx.com:ip:axi_clock_converter:2.1 ddr1_clock_converter]
foreach cell [list $ddr0_clock_converter $ddr1_clock_converter] {
    set_property -dict [list \
        CONFIG.ACLK_ASYNC {1} \
        CONFIG.ADDR_WIDTH {33} \
        CONFIG.DATA_WIDTH {512} \
        CONFIG.ID_WIDTH {8} \
        CONFIG.SYNCHRONIZATION_STAGES {3} \
    ] $cell
}

set peripheral_smc [create_bd_cell -type ip \
    -vlnv xilinx.com:ip:smartconnect:1.0 peripheral_smc]
set_property -dict [list \
    CONFIG.NUM_CLKS {1} \
    CONFIG.NUM_MI {3} \
    CONFIG.NUM_SI {1} \
] $peripheral_smc

set axi_uartlite_0 [create_bd_cell -type ip \
    -vlnv xilinx.com:ip:axi_uartlite:2.0 axi_uartlite_0]
set_property -dict [list \
    CONFIG.C_BAUDRATE $::active_n_fpga::uart_baud \
    CONFIG.C_DATA_BITS {8} \
    CONFIG.C_S_AXI_ACLK_FREQ_HZ $::active_n_fpga::system_clock_hz \
    CONFIG.PARITY {No_Parity} \
] $axi_uartlite_0

set axi_quad_spi_0 [create_bd_cell -type ip \
    -vlnv xilinx.com:ip:axi_quad_spi:3.2 axi_quad_spi_0]
set_property -dict [list \
    CONFIG.Async_Clk {0} \
    CONFIG.C_DUAL_QUAD_MODE {0} \
    CONFIG.C_FIFO_DEPTH {256} \
    CONFIG.C_NUM_SS_BITS {1} \
    CONFIG.C_SCK_RATIO {2} \
    CONFIG.C_SPI_MEMORY {2} \
    CONFIG.C_SPI_MEM_ADDR_BITS {32} \
    CONFIG.C_SPI_MODE {2} \
    CONFIG.C_TYPE_OF_AXI4_INTERFACE {1} \
    CONFIG.C_USE_STARTUP {1} \
    CONFIG.C_USE_STARTUP_INT {1} \
    CONFIG.C_XIP_MODE {1} \
    CONFIG.C_XIP_PERF_MODE {1} \
] $axi_quad_spi_0

connect_bd_intf_net $diff_clock_rtl_0 [get_bd_intf_pins ddr4_0/C0_SYS_CLK]
connect_bd_intf_net $diff_clock_rtl_1 [get_bd_intf_pins ddr4_1/C0_SYS_CLK]
connect_bd_intf_net $ddr4_rtl_0 [get_bd_intf_pins ddr4_0/C0_DDR4]
connect_bd_intf_net $ddr4_rtl_1 [get_bd_intf_pins ddr4_1/C0_DDR4]

connect_bd_intf_net [get_bd_intf_pins active_n_compute_0/M_AXI_DDR0] \
    [get_bd_intf_pins ddr0_dwidth/S_AXI]
connect_bd_intf_net [get_bd_intf_pins ddr0_dwidth/M_AXI] \
    [get_bd_intf_pins ddr0_clock_converter/S_AXI]
connect_bd_intf_net [get_bd_intf_pins ddr0_clock_converter/M_AXI] \
    [get_bd_intf_pins ddr4_0/C0_DDR4_S_AXI]

connect_bd_intf_net [get_bd_intf_pins active_n_compute_0/M_AXI_DDR1] \
    [get_bd_intf_pins ddr1_dwidth/S_AXI]
connect_bd_intf_net [get_bd_intf_pins ddr1_dwidth/M_AXI] \
    [get_bd_intf_pins ddr1_clock_converter/S_AXI]
connect_bd_intf_net [get_bd_intf_pins ddr1_clock_converter/M_AXI] \
    [get_bd_intf_pins ddr4_1/C0_DDR4_S_AXI]

connect_bd_intf_net [get_bd_intf_pins active_n_compute_0/M_AXI_PERIPH] \
    [get_bd_intf_pins peripheral_smc/S00_AXI]
connect_bd_intf_net [get_bd_intf_pins peripheral_smc/M00_AXI] \
    [get_bd_intf_pins axi_uartlite_0/S_AXI]
connect_bd_intf_net [get_bd_intf_pins peripheral_smc/M01_AXI] \
    [get_bd_intf_pins axi_quad_spi_0/AXI_LITE]
connect_bd_intf_net [get_bd_intf_pins peripheral_smc/M02_AXI] \
    [get_bd_intf_pins axi_quad_spi_0/AXI_FULL]

connect_bd_net $sys_clk_p [get_bd_pins clk_wiz_0/clk_in1_p]
connect_bd_net $sys_clk_n [get_bd_pins clk_wiz_0/clk_in1_n]
connect_bd_net $sys_rst_n [get_bd_pins reset_inverter/Op1]
connect_bd_net [get_bd_pins reset_inverter/Res] \
    [get_bd_pins clk_wiz_0/reset] \
    [get_bd_pins ddr4_0/sys_rst] \
    [get_bd_pins ddr4_1/sys_rst] \
    [get_bd_pins rst_system_100m/ext_reset_in] \
    [get_bd_pins rst_ddr4_0/ext_reset_in] \
    [get_bd_pins rst_ddr4_1/ext_reset_in]

connect_bd_net [get_bd_pins clk_wiz_0/locked] \
    [get_bd_pins lock_concat/In0]
connect_bd_net [get_bd_pins ddr4_0/c0_init_calib_complete] \
    [get_bd_pins lock_concat/In1] \
    [get_bd_pins rst_ddr4_0/dcm_locked]
connect_bd_net [get_bd_pins ddr4_1/c0_init_calib_complete] \
    [get_bd_pins lock_concat/In2] \
    [get_bd_pins rst_ddr4_1/dcm_locked]
connect_bd_net [get_bd_pins lock_concat/dout] [get_bd_pins all_locks/Op1]
connect_bd_net [get_bd_pins all_locks/Res] \
    [get_bd_pins rst_system_100m/dcm_locked]

connect_bd_net [get_bd_pins clk_wiz_0/clk_out1] \
    [get_bd_pins active_n_compute_0/clock] \
    [get_bd_pins rst_system_100m/slowest_sync_clk] \
    [get_bd_pins ddr0_dwidth/s_axi_aclk] \
    [get_bd_pins ddr0_dwidth/m_axi_aclk] \
    [get_bd_pins ddr1_dwidth/s_axi_aclk] \
    [get_bd_pins ddr1_dwidth/m_axi_aclk] \
    [get_bd_pins ddr0_clock_converter/s_axi_aclk] \
    [get_bd_pins ddr1_clock_converter/s_axi_aclk] \
    [get_bd_pins peripheral_smc/aclk] \
    [get_bd_pins axi_uartlite_0/s_axi_aclk] \
    [get_bd_pins axi_quad_spi_0/s_axi_aclk] \
    [get_bd_pins axi_quad_spi_0/s_axi4_aclk] \
    [get_bd_pins axi_quad_spi_0/ext_spi_clk]

connect_bd_net [get_bd_pins ddr4_0/c0_ddr4_ui_clk] \
    [get_bd_pins rst_ddr4_0/slowest_sync_clk] \
    [get_bd_pins ddr0_clock_converter/m_axi_aclk]
connect_bd_net [get_bd_pins ddr4_1/c0_ddr4_ui_clk] \
    [get_bd_pins rst_ddr4_1/slowest_sync_clk] \
    [get_bd_pins ddr1_clock_converter/m_axi_aclk]

connect_bd_net [get_bd_pins rst_system_100m/mb_reset] \
    [get_bd_pins active_n_compute_0/reset]
connect_bd_net [get_bd_pins rst_system_100m/interconnect_aresetn] \
    [get_bd_pins ddr0_dwidth/s_axi_aresetn] \
    [get_bd_pins ddr0_dwidth/m_axi_aresetn] \
    [get_bd_pins ddr1_dwidth/s_axi_aresetn] \
    [get_bd_pins ddr1_dwidth/m_axi_aresetn] \
    [get_bd_pins ddr0_clock_converter/s_axi_aresetn] \
    [get_bd_pins ddr1_clock_converter/s_axi_aresetn] \
    [get_bd_pins peripheral_smc/aresetn]
connect_bd_net [get_bd_pins rst_system_100m/peripheral_aresetn] \
    [get_bd_pins axi_uartlite_0/s_axi_aresetn] \
    [get_bd_pins axi_quad_spi_0/s_axi_aresetn] \
    [get_bd_pins axi_quad_spi_0/s_axi4_aresetn]

connect_bd_net [get_bd_pins rst_ddr4_0/interconnect_aresetn] \
    [get_bd_pins ddr0_clock_converter/m_axi_aresetn]
connect_bd_net [get_bd_pins rst_ddr4_1/interconnect_aresetn] \
    [get_bd_pins ddr1_clock_converter/m_axi_aresetn]
connect_bd_net [get_bd_pins rst_ddr4_0/peripheral_aresetn] \
    [get_bd_pins ddr4_0/c0_ddr4_aresetn]
connect_bd_net [get_bd_pins rst_ddr4_1/peripheral_aresetn] \
    [get_bd_pins ddr4_1/c0_ddr4_aresetn]

# Tag the reset/status nets for debug so the post-synthesis "Set Up Debug" flow
# can probe them directly at their block-design sources (no packed reset_debug
# bus routed through active_n_compute). Order matches the former reset_debug
# concat bits 0..7.
foreach dbg_pin {
    reset_inverter/Res
    clk_wiz_0/locked
    ddr4_0/c0_init_calib_complete
    ddr4_1/c0_init_calib_complete
    rst_system_100m/interconnect_aresetn
    rst_system_100m/mb_reset
    rst_ddr4_0/peripheral_aresetn
    rst_ddr4_1/peripheral_aresetn
} {
    set_property HDL_ATTRIBUTE.DEBUG true \
        [get_bd_nets -of_objects [get_bd_pins $dbg_pin]]
}

connect_bd_net $fdt_uart_rxd [get_bd_pins axi_uartlite_0/rx]
connect_bd_net $fdt_uart_txd [get_bd_pins axi_uartlite_0/tx]

active_n_connect_optional const_zero/dout {
    rst_system_100m/mb_debug_sys_rst
    rst_ddr4_0/mb_debug_sys_rst
    rst_ddr4_1/mb_debug_sys_rst
    axi_quad_spi_0/gsr
    axi_quad_spi_0/gts
    axi_quad_spi_0/usrcclkts
}
active_n_connect_optional const_one/dout {
    axi_quad_spi_0/keyclearb
    axi_quad_spi_0/usrdoneo
    axi_quad_spi_0/usrdonets
}

create_bd_addr_seg \
    -range $::active_n_fpga::ddr_local_size \
    -offset 0x000000000 \
    [get_bd_addr_spaces active_n_compute_0/M_AXI_DDR0] \
    [get_bd_addr_segs ddr4_0/C0_DDR4_MEMORY_MAP/C0_DDR4_ADDRESS_BLOCK] \
    SEG_DDR4_0
create_bd_addr_seg \
    -range $::active_n_fpga::ddr_local_size \
    -offset 0x000000000 \
    [get_bd_addr_spaces active_n_compute_0/M_AXI_DDR1] \
    [get_bd_addr_segs ddr4_1/C0_DDR4_MEMORY_MAP/C0_DDR4_ADDRESS_BLOCK] \
    SEG_DDR4_1

create_bd_addr_seg \
    -range 0x00010000 \
    -offset 0x10000000 \
    [get_bd_addr_spaces active_n_compute_0/M_AXI_PERIPH] \
    [get_bd_addr_segs axi_uartlite_0/S_AXI/Reg] \
    SEG_UARTLITE
create_bd_addr_seg \
    -range 0x00010000 \
    -offset 0x10010000 \
    [get_bd_addr_spaces active_n_compute_0/M_AXI_PERIPH] \
    [get_bd_addr_segs axi_quad_spi_0/AXI_LITE/Reg] \
    SEG_QSPI_CONTROL
# AXI Quad SPI names the AXI_FULL address block aximm/MEM0.
create_bd_addr_seg \
    -range 0x08000000 \
    -offset 0x00000000 \
    [get_bd_addr_spaces active_n_compute_0/M_AXI_PERIPH] \
    [get_bd_addr_segs axi_quad_spi_0/aximm/MEM0] \
    SEG_QSPI_XIP

validate_bd_design
save_bd_design
