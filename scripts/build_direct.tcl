# Build without the Vivado Run Manager to avoid Windows cscript dependency.
set script_dir [file normalize [file dirname [info script]]]
set project_root [file normalize [file join $script_dir ".."]]
set report_dir [file join $project_root "doc" "reports"]
set bit_dir [file join $project_root "prj" "quiz_buzzer" "quiz_buzzer.runs" "impl_1"]
set bit_file [file join $bit_dir "top_quiz_buzzer.bit"]

if {![file exists $report_dir]} {
    file mkdir $report_dir
}
if {![file exists $bit_dir]} {
    file mkdir $bit_dir
}

read_verilog [glob [file join $project_root "rtl" "*.v"]]
read_xdc [file join $project_root "constraints" "quiz_buzzer.xdc"]
set initial_critical [get_msg_config -count -severity {CRITICAL WARNING}]

synth_design -top top_quiz_buzzer -part xc7z020clg400-2
set final_critical [get_msg_config -count -severity {CRITICAL WARNING}]
if {$final_critical > $initial_critical} {
    error "Synthesis emitted new critical warnings"
}
opt_design
place_design
phys_opt_design -hold_fix
route_design

write_checkpoint -force [file join $bit_dir "top_quiz_buzzer_routed.dcp"]
report_timing_summary -file [file join $report_dir "timing_summary.rpt"]
report_drc -file [file join $report_dir "drc.rpt"]
report_utilization -file [file join $report_dir "utilization.rpt"]
report_route_status -file [file join $report_dir "route_status.rpt"]
report_clock_utilization -file [file join $report_dir "clock_utilization.rpt"]

set setup_path [get_timing_paths -delay_type max -max_paths 1]
set wns [get_property SLACK $setup_path]
set hold_path [get_timing_paths -delay_type min -max_paths 1]
set whs [get_property SLACK $hold_path]
puts "WNS: $wns ns"
puts "WHS: $whs ns"
if {$wns < 0} {
    error "Timing failed with WNS $wns ns"
}
if {$whs < 0} {
    error "Timing failed with WHS $whs ns"
}

set drc_errors {}
foreach violation [get_drc_violations -quiet] {
    if {[get_property SEVERITY $violation] eq "Error"} {
        lappend drc_errors $violation
    }
}
if {[llength $drc_errors] != 0} {
    error "DRC errors detected: $drc_errors"
}

write_bitstream -force $bit_file
puts "BUILD PASSED"
puts "BITSTREAM: $bit_file"
