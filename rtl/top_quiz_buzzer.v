// Module: top_quiz_buzzer
// Purpose: Connect the quiz controller, keypad, display and alert hardware.
`timescale 1ns / 1ps

module top_quiz_buzzer #(
    parameter integer KEY_DEBOUNCE_COUNT     = 1_000_000,
    parameter integer MS_DIV                 = 50_000,
    parameter integer TICKS_PER_SECOND       = 1_000,
    parameter integer BLINK_HALF_MS          = 250,
    parameter integer SEG_SCAN_COUNT         = 50_000,
    parameter integer KEYPAD_DEBOUNCE_SAMPLES = 4
) (
    input  wire       sys_clk,
    input  wire       sys_rst_n,
    input  wire [7:0] player_key_n,
    input  wire [3:0] key_row_n,
    output wire [3:0] key_col_n,
    output wire [7:0] seg_number,
    output wire [3:0] seg_choice,
    output wire       beep,
    output wire [1:0] led
);

    wire       tick_1ms;
    wire       tick_1s;
    wire       blink_2hz;
    wire [4:0] keypad_key_value;
    wire       keypad_press;
    wire [7:0] player_pressed;
    wire [7:0] player_stable;
    wire [2:0] state;
    wire [7:0] remaining_time;
    wire [3:0] winner_group;
    wire [7:0] cfg_time;
    wire [7:0] cfg_time_bcd;
    wire [3:0] cfg_players;
    wire       setup_field;
    wire       setup_edit_active;
    wire [1:0] setup_time_len;
    wire [7:0] setup_time_draft;
    wire       setup_player_len;
    wire [3:0] setup_player_draft;
    wire       config_error_pulse;
    wire [15:0] seg_number_in;
    wire [3:0]  seg_blank;

    tick_generator #(
        .MS_DIV           (MS_DIV),
        .TICKS_PER_SECOND (TICKS_PER_SECOND),
        .BLINK_HALF_MS    (BLINK_HALF_MS)
    ) u_tick_generator (
        .clk       (sys_clk),
        .rst_n     (sys_rst_n),
        .tick_1ms  (tick_1ms),
        .tick_1s   (tick_1s),
        .blink_2hz (blink_2hz)
    );

    genvar player_index;
    generate
        for (player_index = 0; player_index < 8; player_index = player_index + 1) begin : gen_player_debounce
            key_sync_debounce #(
                .CNT_MAX (KEY_DEBOUNCE_COUNT)
            ) u_player_debounce (
                .clk               (sys_clk),
                .rst_n             (sys_rst_n),
                .key_in            (player_key_n[player_index]),
                .key_stable        (player_stable[player_index]),
                .key_pressed_pulse (player_pressed[player_index])
            );
        end
    endgenerate

    keypad_scan #(
        .DEBOUNCE_SAMPLES (KEYPAD_DEBOUNCE_SAMPLES)
    ) u_keypad_scan (
        .clk       (sys_clk),
        .rst_n     (sys_rst_n),
        .tick_1ms  (tick_1ms),
        .key_row_n (key_row_n),
        .key_col_n (key_col_n),
        .key_value (keypad_key_value),
        .key_press (keypad_press)
    );

    quiz_controller u_quiz_controller (
        .clk                (sys_clk),
        .rst_n              (sys_rst_n),
        .tick_1s            (tick_1s),
        .keypad_value       (keypad_key_value),
        .keypad_press       (keypad_press),
        .player_pressed     (player_pressed),
        .state              (state),
        .remaining_time     (remaining_time),
        .winner_group       (winner_group),
        .cfg_time           (cfg_time),
        .cfg_time_bcd       (cfg_time_bcd),
        .cfg_players        (cfg_players),
        .setup_field        (setup_field),
        .setup_edit_active  (setup_edit_active),
        .setup_time_len     (setup_time_len),
        .setup_time_draft   (setup_time_draft),
        .setup_player_len   (setup_player_len),
        .setup_player_draft (setup_player_draft),
        .config_error_pulse (config_error_pulse)
    );

    display_formatter u_display_formatter (
        .state              (state),
        .remaining_time     (remaining_time),
        .winner_group       (winner_group),
        .cfg_time_bcd       (cfg_time_bcd),
        .cfg_players        (cfg_players),
        .setup_field        (setup_field),
        .setup_edit_active  (setup_edit_active),
        .setup_time_len     (setup_time_len),
        .setup_time_draft   (setup_time_draft),
        .setup_player_len   (setup_player_len),
        .setup_player_draft (setup_player_draft),
        .blink_2hz          (blink_2hz),
        .seg_number_in      (seg_number_in),
        .seg_blank          (seg_blank)
    );

    seg #(
        .CNT_WAIT_MAX (SEG_SCAN_COUNT)
    ) u_seg (
        .clk           (sys_clk),
        .rst_n         (sys_rst_n),
        .seg_number_in (seg_number_in),
        .seg_blank     (seg_blank),
        .seg_number    (seg_number),
        .seg_choice    (seg_choice)
    );

    alert_generator u_alert_generator (
        .clk                (sys_clk),
        .rst_n              (sys_rst_n),
        .tick_1ms           (tick_1ms),
        .state              (state),
        .config_error_pulse (config_error_pulse),
        .beep               (beep),
        .led                (led)
    );

endmodule
