# Clock constraint
create_clock -period 20.000 -name sys_clk [get_ports sys_clk]

# System clock and reset
set_property -dict {PACKAGE_PIN U18 IOSTANDARD LVCMOS33} [get_ports sys_clk]
set_property -dict {PACKAGE_PIN N16 IOSTANDARD LVCMOS33} [get_ports sys_rst_n]

# Eight active-low contestant keys on J3 odd pins
set_property -dict {PACKAGE_PIN N17 IOSTANDARD LVCMOS33 PULLTYPE PULLUP} [get_ports {player_key_n[0]}]
set_property -dict {PACKAGE_PIN V20 IOSTANDARD LVCMOS33 PULLTYPE PULLUP} [get_ports {player_key_n[1]}]
set_property -dict {PACKAGE_PIN R17 IOSTANDARD LVCMOS33 PULLTYPE PULLUP} [get_ports {player_key_n[2]}]
set_property -dict {PACKAGE_PIN W19 IOSTANDARD LVCMOS33 PULLTYPE PULLUP} [get_ports {player_key_n[3]}]
set_property -dict {PACKAGE_PIN P16 IOSTANDARD LVCMOS33 PULLTYPE PULLUP} [get_ports {player_key_n[4]}]
set_property -dict {PACKAGE_PIN Y19 IOSTANDARD LVCMOS33 PULLTYPE PULLUP} [get_ports {player_key_n[5]}]
set_property -dict {PACKAGE_PIN R18 IOSTANDARD LVCMOS33 PULLTYPE PULLUP} [get_ports {player_key_n[6]}]
set_property -dict {PACKAGE_PIN V18 IOSTANDARD LVCMOS33 PULLTYPE PULLUP} [get_ports {player_key_n[7]}]

# 4x4 matrix keyboard rows
set_property -dict {PACKAGE_PIN Y14 IOSTANDARD LVCMOS33 PULLTYPE PULLUP} [get_ports {key_row_n[0]}]
set_property -dict {PACKAGE_PIN U14 IOSTANDARD LVCMOS33 PULLTYPE PULLUP} [get_ports {key_row_n[1]}]
set_property -dict {PACKAGE_PIN V12 IOSTANDARD LVCMOS33 PULLTYPE PULLUP} [get_ports {key_row_n[2]}]
set_property -dict {PACKAGE_PIN W14 IOSTANDARD LVCMOS33 PULLTYPE PULLUP} [get_ports {key_row_n[3]}]

# 4x4 matrix keyboard columns
set_property -dict {PACKAGE_PIN V15 IOSTANDARD LVCMOS33} [get_ports {key_col_n[0]}]
set_property -dict {PACKAGE_PIN U15 IOSTANDARD LVCMOS33} [get_ports {key_col_n[1]}]
set_property -dict {PACKAGE_PIN W13 IOSTANDARD LVCMOS33} [get_ports {key_col_n[2]}]
set_property -dict {PACKAGE_PIN W15 IOSTANDARD LVCMOS33} [get_ports {key_col_n[3]}]

# Four-digit seven-segment display
set_property -dict {PACKAGE_PIN U5  IOSTANDARD LVCMOS33} [get_ports {seg_number[0]}]
set_property -dict {PACKAGE_PIN U10 IOSTANDARD LVCMOS33} [get_ports {seg_number[1]}]
set_property -dict {PACKAGE_PIN W8  IOSTANDARD LVCMOS33} [get_ports {seg_number[2]}]
set_property -dict {PACKAGE_PIN T5  IOSTANDARD LVCMOS33} [get_ports {seg_number[3]}]
set_property -dict {PACKAGE_PIN T11 IOSTANDARD LVCMOS33} [get_ports {seg_number[4]}]
set_property -dict {PACKAGE_PIN U7  IOSTANDARD LVCMOS33} [get_ports {seg_number[5]}]
set_property -dict {PACKAGE_PIN U9  IOSTANDARD LVCMOS33} [get_ports {seg_number[6]}]
set_property -dict {PACKAGE_PIN V7  IOSTANDARD LVCMOS33} [get_ports {seg_number[7]}]

set_property -dict {PACKAGE_PIN T9 IOSTANDARD LVCMOS33} [get_ports {seg_choice[0]}]
set_property -dict {PACKAGE_PIN U8 IOSTANDARD LVCMOS33} [get_ports {seg_choice[1]}]
set_property -dict {PACKAGE_PIN V8 IOSTANDARD LVCMOS33} [get_ports {seg_choice[2]}]
set_property -dict {PACKAGE_PIN V5 IOSTANDARD LVCMOS33} [get_ports {seg_choice[3]}]

# Buzzer and LEDs
set_property -dict {PACKAGE_PIN M14 IOSTANDARD LVCMOS33} [get_ports beep]
set_property -dict {PACKAGE_PIN H15 IOSTANDARD LVCMOS33} [get_ports {led[0]}]
set_property -dict {PACKAGE_PIN L15 IOSTANDARD LVCMOS33} [get_ports {led[1]}]

# Human-operated inputs and slow indication outputs are asynchronous I/O.
set_false_path -from [get_ports {player_key_n[*]}]
set_false_path -from [get_ports {key_row_n[*]}]
set_false_path -to [get_ports {key_col_n[*]}]
set_false_path -to [get_ports {seg_number[*]}]
set_false_path -to [get_ports {seg_choice[*]}]
set_false_path -to [get_ports beep]
set_false_path -to [get_ports {led[*]}]
