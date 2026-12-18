# Use the direct build flow. Vivado Run Manager depends on cscript on some
# Windows installations and may fail before synthesis starts.
set script_dir [file normalize [file dirname [info script]]]
source [file join $script_dir "build_direct.tcl"]
