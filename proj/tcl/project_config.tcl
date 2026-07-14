namespace eval active_n_fpga {
    variable vivado_version "2025.2"
    variable project_name "active_n_vu13p"
    variable design_name "active_n_bd"
    variable part "xcvu13p-fhgb2104-2-i"

    variable board_clock_hz 300000000
    variable system_clock_hz 100000000

    variable num_pu 64
    variable num_mc 2
    variable ddr_local_size 0x100000000
    variable ddr_memory_part "MTA8ATF1G64HZ-2G3"

    variable flash_size_mbit 1024
    variable flash_physical_offset 0x07000000
    variable flash_window_size 0x01000000

    variable uart_baud 115200
}

