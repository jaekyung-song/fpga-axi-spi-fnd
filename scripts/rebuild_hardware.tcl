# Recreate the hardware project from the archived BD Tcl and selected sources.
# Run from Vivado 2020.2. All project output stays in build/vivado_rebuild/.
set script_dir [file dirname [file normalize [info script]]]
set root [file dirname $script_dir]
set out [file join $root build vivado_rebuild]
if {[version -short] ne "2020.2"} {error "Vivado 2020.2 required"}
set board [get_board_parts -quiet digilentinc.com:basys3:part0:1.2]
if {[llength $board] == 0} {error "Basys3 board part 1.2 not found. Install the original Digilent board files before retrying."}
if {[file exists $out]} {error "Output directory already exists: $out. Rename it before retrying."}
set rtl [list [file join $root rtl fnd_controller.v] [file join $root rtl spi_slave.v] [file join $root rtl spi_fnd_controller.v]]
set xdc [file join $root constraints Basys-3-Master.xdc]
set bd_script [file join $script_dir spi_design_1_bd.tcl]
foreach f [concat $rtl [list $xdc $bd_script [file join $root ip_repo spi_1.0 component.xml]]] {
    if {![file isfile $f]} {error "Missing required file: $f"}
}
create_project axi_spi_fnd_rebuild $out -part xc7a35tcpg236-1
set_property board_part [lindex $board 0] [current_project]
set_property target_language Verilog [current_project]
set_property ip_repo_paths [list [file join $root ip_repo spi_1.0]] [current_project]
update_ip_catalog
add_files -norecurse $rtl
update_compile_order -fileset sources_1
source $bd_script
set bd [get_files -quiet */spi_design_1.bd]
if {[llength $bd] != 1} {error "Expected exactly one recreated block design"}
current_bd_design spi_design_1
validate_bd_design
save_bd_design
generate_target all $bd
set wrapper [make_wrapper -files $bd -top]
add_files -norecurse $wrapper
add_files -fileset constrs_1 -norecurse $xdc
set_property top spi_design_1_wrapper [get_filesets sources_1]
update_compile_order -fileset sources_1
puts "RESTORE_PROJECT_PASS"
puts "Project: [file join $out axi_spi_fnd_rebuild.xpr]"
puts "Scope: BD validation and output generation only; synthesis/implementation/Vitis not yet run."
close_project
