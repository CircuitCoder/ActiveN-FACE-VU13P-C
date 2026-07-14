set script_dir [file dirname [file normalize [info script]]]
set proj_dir [file dirname $script_dir]
set fpga_dir [file dirname $proj_dir]
set repo_root [file dirname $fpga_dir]
source [file join $script_dir project_config.tcl]

set current_vivado [version -short]
if {![string match "$::active_n_fpga::vivado_version*" $current_vivado]} {
    puts "WARNING: project scripts target Vivado $::active_n_fpga::vivado_version; running $current_vivado"
}

set generated_dir [file join $repo_root generated system]
set config_json [file join $generated_dir System.config.json]
set filelist [file join $generated_dir filelist.f]
set generated_fetch [file join $generated_dir Fetch.sv]

foreach required [list $config_json $filelist $generated_fetch] {
    if {![file exists $required]} {
        error "Missing generated system RTL artifact: $required"
    }
}

set config_fd [open $config_json r]
set config_text [read $config_fd]
close $config_fd
if {![regexp {"numPU"[[:space:]]*:[[:space:]]*64} $config_text] ||
    ![regexp {"numMC"[[:space:]]*:[[:space:]]*2} $config_text] ||
    ![regexp {"initVec"[[:space:]]*:[[:space:]]*"0x60000000"} $config_text] ||
    [regexp -all {"0x100000000"} $config_text] != 2} {
    error "generated/system is not the required 64-PU, 2-MC, 4-GiB-per-MC, INITVEC=0x60000000 configuration"
}

set fetch_fd [open $generated_fetch r]
set fetch_text [read $fetch_fd]
close $fetch_fd
if {![regexp {32'h60000000} $fetch_text]} {
    error "generated/system/Fetch.sv does not contain INITVEC 0x60000000"
}

set build_root [file join $proj_dir build]
set project_dir [file join $build_root $::active_n_fpga::project_name]
set project_file [file join $project_dir "$::active_n_fpga::project_name.xpr"]
if {[file exists $project_file]} {
    error "Vivado project already exists: $project_file"
}
file mkdir $build_root

create_project $::active_n_fpga::project_name $project_dir \
    -part $::active_n_fpga::part
set_property target_language Verilog [current_project]
set_property simulator_language Mixed [current_project]
set_property default_lib xil_defaultlib [current_project]

set cvfpu_dir [file join $repo_root dep cvfpu src]
set cvfpu_headers [list \
    [file join $cvfpu_dir common_cells include common_cells registers.svh] \
]
set cvfpu_sources [list \
    [file join $cvfpu_dir fpnew_pkg.sv] \
    [file join $cvfpu_dir fpnew_cast_multi.sv] \
    [file join $cvfpu_dir fpnew_classifier.sv] \
    [file join $cvfpu_dir fpnew_fma.sv] \
    [file join $cvfpu_dir fpnew_fma_multi.sv] \
    [file join $cvfpu_dir fpnew_noncomp.sv] \
    [file join $cvfpu_dir fpnew_opgroup_block.sv] \
    [file join $cvfpu_dir fpnew_opgroup_fmt_slice.sv] \
    [file join $cvfpu_dir fpnew_opgroup_multifmt_slice.sv] \
    [file join $cvfpu_dir fpnew_rounding.sv] \
    [file join $cvfpu_dir fpnew_top.sv] \
    [file join $cvfpu_dir common_cells src cf_math_pkg.sv] \
    [file join $cvfpu_dir common_cells src lzc.sv] \
    [file join $cvfpu_dir common_cells src rr_arb_tree.sv] \
    [file join $repo_root FPU.sv] \
]
foreach source [concat $cvfpu_headers $cvfpu_sources] {
    if {![file exists $source]} {
        error "Missing FPU source or header: $source"
    }
}
add_files -norecurse -fileset sources_1 $cvfpu_headers
set_property file_type {Verilog Header} [get_files $cvfpu_headers]
add_files -norecurse -fileset sources_1 $cvfpu_sources

set generated_sources {}
set filelist_fd [open $filelist r]
while {[gets $filelist_fd line] >= 0} {
    set line [string trim $line]
    if {$line eq "" || [string match "#*" $line]} {
        continue
    }
    set source [file normalize [file join $generated_dir $line]]
    if {![file exists $source]} {
        close $filelist_fd
        error "Generated RTL filelist entry does not exist: $source"
    }
    lappend generated_sources $source
}
close $filelist_fd
add_files -norecurse -fileset sources_1 $generated_sources

set active_n_compute_rtl [file join $proj_dir rtl active_n_compute.sv]
set custom_rtl [list \
    [file join $proj_dir rtl global_mem_axi_bridge.sv] \
    [file join $proj_dir rtl peripheral_axi_bridge.sv] \
    $active_n_compute_rtl \
]
add_files -norecurse -fileset sources_1 $custom_rtl
# Vivado block-design module references require a Verilog top file.
set_property file_type Verilog [get_files $active_n_compute_rtl]

set_property include_dirs [list \
    [file join $cvfpu_dir common_cells include] \
] [get_filesets sources_1]

# The debug core (ILA + dbg_hub) is not scripted here. Every net worth probing
# is tagged for debug: the individual native request/response fields and the
# individual AXI channel signals carry (* mark_debug = "true" *) in
# fpga/proj/rtl/active_n_compute.sv, and the eight reset/status nets are tagged
# at their block-design sources with HDL_ATTRIBUTE.DEBUG in create_bd.tcl. The
# ILA is inserted after synthesis with the Vivado "Set Up Debug" flow: Open
# Synthesized Design -> Tools -> Set Up Debug, which auto-discovers the marked
# nets. Recommended settings there are sample depth 2048, "Advanced trigger"
# enabled, and "Capture control" enabled.

update_compile_order -fileset sources_1
source [file join $script_dir create_bd.tcl]

set bd_file [get_files "$::active_n_fpga::design_name.bd"]
set wrapper_files [make_wrapper -files $bd_file -top]
add_files -norecurse -fileset sources_1 $wrapper_files
set_property top "${::active_n_fpga::design_name}_wrapper" \
    [get_filesets sources_1]

set board_io_xdc [file join $proj_dir constraints board_io.xdc]
set qspi_xdc [file join $proj_dir constraints qspi_config.xdc]
set ddr0_xdc [file join $proj_dir constraints ddr4_c0.xdc]
set ddr1_xdc [file join $proj_dir constraints ddr4_c1.xdc]
foreach constraint [list $board_io_xdc $qspi_xdc $ddr0_xdc $ddr1_xdc] {
    if {![file exists $constraint]} {
        error "Missing constraint file: $constraint"
    }
}
add_files -norecurse -fileset constrs_1 [list \
    $board_io_xdc $ddr0_xdc $ddr1_xdc $qspi_xdc]
set_property PROCESSING_ORDER EARLY [get_files $board_io_xdc]
set_property PROCESSING_ORDER LATE [get_files $qspi_xdc]

update_compile_order -fileset sources_1
update_compile_order -fileset sim_1

# Enable global register retiming for synthesis.
#
# Retiming rebalances long combinational paths across existing register
# boundaries. The dominant timing bottleneck is the single-cycle cvFPU FP32 FMA
# (exec operand registers -> fpu/r_held, ~62 logic levels). FPU.sv now declares
# r_held as a free-running register tagged (* retiming_backward = 1 *); together
# with this switch Vivado pushes r_held backward into the FMA cloud, splitting
# that path across the two pipeline cycles that already exist
# (operands -> r_held -> regfile writeback) with no added latency.
#
# This affects only logic synthesized in this top run: the generated ActiveN
# system, the cvFPU sources, and the custom bridges. Xilinx-vendored IP (the two
# DDR4 MIGs, SmartConnect, UARTLite, and AXI Quad SPI) is synthesized
# out-of-context in its own runs and is therefore left untouched. The debug
# core inserted post-synthesis by "Set Up Debug" is likewise outside synth_1.
set_property STEPS.SYNTH_DESIGN.ARGS.GLOBAL_RETIMING on [get_runs synth_1]

puts "Created Vivado project: $project_file"
puts "No synthesis, implementation, or bitstream build was launched."
