# Refresh source and simulation file lists in the existing project.
set script_dir [file normalize [file dirname [info script]]]
set project_root [file normalize [file join $script_dir ".."]]
set project_file [file join $project_root "prj" "quiz_buzzer" "quiz_buzzer.xpr"]

open_project $project_file
add_files -fileset sim_1 -norecurse \
    [file join $project_root "sim" "tb_alert_generator.v"] \
    [file join $project_root "sim" "tb_display_chain.v"]
update_compile_order -fileset sources_1
update_compile_order -fileset sim_1
close_project

puts "PROJECT UPDATED"
