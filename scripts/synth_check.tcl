# Run synthesis alone and fail on multi-driven-net critical warnings.
set script_dir [file normalize [file dirname [info script]]]
set project_root [file normalize [file join $script_dir ".."]]
set report_dir [file join $project_root "doc" "reports"]

if {![file exists $report_dir]} {
    file mkdir $report_dir
}

read_verilog [glob [file join $project_root "rtl" "*.v"]]
read_xdc [file join $project_root "constraints" "quiz_buzzer.xdc"]
set initial_critical [get_msg_config -count -severity {CRITICAL WARNING}]
synth_design -top top_quiz_buzzer -part xc7z020clg400-2
set final_critical [get_msg_config -count -severity {CRITICAL WARNING}]
if {$final_critical > $initial_critical} {
    error "Synthesis emitted new critical warnings"
}
write_checkpoint -force [file join $report_dir "synthesized.dcp"]
puts "SYNTHESIS PASSED"
