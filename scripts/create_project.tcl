# Create the quiz buzzer Vivado project.
set script_dir [file normalize [file dirname [info script]]]
set project_root [file normalize [file join $script_dir ".."]]
set project_name "quiz_buzzer"
set project_dir [file join $project_root "prj" $project_name]

create_project -force $project_name $project_dir -part xc7z020clg400-2

add_files -norecurse [glob [file join $project_root "rtl" "*.v"]]
add_files -fileset constrs_1 -norecurse \
    [file join $project_root "constraints" "quiz_buzzer.xdc"]
add_files -fileset sim_1 -norecurse \
    [file join $project_root "sim" "tb_top_quiz_buzzer.v"] \
    [file join $project_root "sim" "tb_keypad_scan.v"] \
    [file join $project_root "sim" "tb_key_sync_debounce.v"] \
    [file join $project_root "sim" "tb_tick_generator.v"] \
    [file join $project_root "sim" "tb_alert_generator.v"] \
    [file join $project_root "sim" "tb_display_chain.v"]

set_property top top_quiz_buzzer [current_fileset]
set_property top tb_top_quiz_buzzer [get_filesets sim_1]
update_compile_order -fileset sources_1
update_compile_order -fileset sim_1

puts "PROJECT CREATED: [file normalize [get_property DIRECTORY [current_project]]]"
