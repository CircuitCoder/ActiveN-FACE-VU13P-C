set script_dir [file dirname [file normalize [info script]]]
source [file join $script_dir project_config.tcl]

if {[llength $argv] != 3} {
    error "Usage: vivado -mode batch -source tcl/make_flash_image.tcl -tclargs <design.bit> <software.bin> <output.mcs>"
}

set bitstream [file normalize [lindex $argv 0]]
set software [file normalize [lindex $argv 1]]
set output [file normalize [lindex $argv 2]]

foreach input [list $bitstream $software] {
    if {![file isfile $input]} {
        error "Input file does not exist: $input"
    }
}

set flash_bytes [expr {$::active_n_fpga::flash_size_mbit * 1024 * 1024 / 8}]
set software_offset [expr {$::active_n_fpga::flash_physical_offset}]
set software_window [expr {$::active_n_fpga::flash_window_size}]
set bitstream_size [file size $bitstream]
set software_size [file size $software]

if {$bitstream_size > $software_offset} {
    error [format \
        "Bitstream is %d bytes and overlaps software offset 0x%08X" \
        $bitstream_size $software_offset]
}
if {$software_size > $software_window} {
    error [format \
        "Software image is %d bytes and exceeds the 0x%08X-byte window" \
        $software_size $software_window]
}
if {$software_offset + $software_size > $flash_bytes} {
    error "Software image exceeds the physical QSPI flash capacity"
}

file mkdir [file dirname $output]
set offset_text [format 0x%08X $software_offset]
write_cfgmem \
    -force \
    -format mcs \
    -interface SPIx4 \
    -size $::active_n_fpga::flash_size_mbit \
    -loadbit "up 0x00000000 $bitstream" \
    -loaddata "up $offset_text $software" \
    -file $output

puts "Created QSPI image: $output"
puts "FPGA configuration offset: 0x00000000"
puts "ActiveN software offset: $offset_text"
