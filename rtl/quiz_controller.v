// Module: quiz_controller
// Purpose: Run configuration input, round control and first-key arbitration.
`timescale 1ns / 1ps

module quiz_controller (
    input  wire       clk,
    input  wire       rst_n,
    input  wire       tick_1s,
    input  wire [4:0] keypad_value,
    input  wire       keypad_press,
    input  wire [7:0] player_pressed,
    output reg  [2:0] state,
    output reg  [7:0] remaining_time,
    output reg  [3:0] winner_group,
    output reg  [7:0] cfg_time,
    output reg  [7:0] cfg_time_bcd,
    output reg  [3:0] cfg_players,
    output reg        setup_field,
    output reg        setup_edit_active,
    output reg  [1:0] setup_time_len,
    output reg  [7:0] setup_time_draft,
    output reg        setup_player_len,
    output reg  [3:0] setup_player_draft,
    output reg        config_error_pulse
);

    localparam [2:0] ST_IDLE    = 3'd0;
    localparam [2:0] ST_SETUP   = 3'd1;
    localparam [2:0] ST_ARMED   = 3'd2;
    localparam [2:0] ST_WINNER  = 3'd3;
    localparam [2:0] ST_EARLY   = 3'd4;
    localparam [2:0] ST_TIMEOUT = 3'd5;

    localparam [4:0] KEY_SETUP    = 5'd10;
    localparam [4:0] KEY_RESET    = 5'd11;
    localparam [4:0] KEY_START    = 5'd12;
    localparam [4:0] KEY_TIME     = 5'd13;
    localparam [4:0] KEY_PLAYERS  = 5'd14;
    localparam [4:0] KEY_DELETE   = 5'd15;

    wire [7:0] eligible_players;
    wire [3:0] candidate_group;
    wire [7:0] draft_time_bin;
    wire       draft_time_valid;
    wire       draft_players_valid;

    assign eligible_players = player_pressed & player_mask(cfg_players);
    assign candidate_group  = priority_group(eligible_players);
    assign draft_time_bin   = ({4'd0, setup_time_draft[7:4]} * 8'd10) +
                              {4'd0, setup_time_draft[3:0]};
    assign draft_time_valid = setup_edit_active && !setup_field &&
                              (setup_time_len == 2'd2) &&
                              (draft_time_bin >= 8'd10) &&
                              (draft_time_bin <= 8'd99);
    assign draft_players_valid = setup_edit_active && setup_field &&
                                 setup_player_len &&
                                 (setup_player_draft >= 4'd2) &&
                                 (setup_player_draft <= 4'd8);

    function [7:0] player_mask;
        input [3:0] count;
        begin
            case (count)
                4'd2: player_mask = 8'b0000_0011;
                4'd3: player_mask = 8'b0000_0111;
                4'd4: player_mask = 8'b0000_1111;
                4'd5: player_mask = 8'b0001_1111;
                4'd6: player_mask = 8'b0011_1111;
                4'd7: player_mask = 8'b0111_1111;
                4'd8: player_mask = 8'b1111_1111;
                default: player_mask = 8'b0000_0000;
            endcase
        end
    endfunction

    function [3:0] priority_group;
        input [7:0] pressed;
        begin
            if (pressed[0]) begin
                priority_group = 4'd1;
            end
            else if (pressed[1]) begin
                priority_group = 4'd2;
            end
            else if (pressed[2]) begin
                priority_group = 4'd3;
            end
            else if (pressed[3]) begin
                priority_group = 4'd4;
            end
            else if (pressed[4]) begin
                priority_group = 4'd5;
            end
            else if (pressed[5]) begin
                priority_group = 4'd6;
            end
            else if (pressed[6]) begin
                priority_group = 4'd7;
            end
            else if (pressed[7]) begin
                priority_group = 4'd8;
            end
            else begin
                priority_group = 4'd0;
            end
        end
    endfunction

    always @(posedge clk) begin
        if (!rst_n) begin
            state               <= ST_IDLE;
            remaining_time      <= 8'd30;
            winner_group        <= 4'd0;
            cfg_time            <= 8'd30;
            cfg_time_bcd        <= 8'h30;
            cfg_players         <= 4'd8;
            setup_field         <= 1'b0;
            setup_edit_active   <= 1'b0;
            setup_time_len      <= 2'd0;
            setup_time_draft    <= 8'h00;
            setup_player_len    <= 1'b0;
            setup_player_draft  <= 4'h0;
            config_error_pulse  <= 1'b0;
        end
        else begin
            config_error_pulse <= 1'b0;

            if (keypad_press && (keypad_value == KEY_RESET)) begin
                state              <= ST_IDLE;
                remaining_time     <= cfg_time;
                winner_group       <= 4'd0;
                setup_field        <= 1'b0;
                setup_edit_active  <= 1'b0;
                setup_time_len     <= 2'd0;
                setup_time_draft   <= 8'h00;
                setup_player_len   <= 1'b0;
                setup_player_draft <= 4'h0;
            end
            else begin
                case (state)
                    ST_IDLE: begin
                        if (keypad_press && (keypad_value == KEY_SETUP)) begin
                            state              <= ST_SETUP;
                            remaining_time     <= cfg_time;
                            winner_group       <= 4'd0;
                            setup_field        <= 1'b0;
                            setup_edit_active  <= 1'b0;
                            setup_time_len     <= 2'd0;
                            setup_time_draft   <= 8'h00;
                            setup_player_len   <= 1'b0;
                            setup_player_draft <= 4'h0;
                        end
                        else if (keypad_press && (keypad_value == KEY_START)) begin
                            state          <= ST_ARMED;
                            remaining_time <= cfg_time;
                            winner_group   <= 4'd0;
                        end
                        else if (candidate_group != 4'd0) begin
                            state        <= ST_EARLY;
                            winner_group <= candidate_group;
                        end
                    end

                    ST_SETUP: begin
                        if (keypad_press) begin
                            case (keypad_value)
                                KEY_SETUP: begin
                                    if (setup_edit_active && !draft_time_valid &&
                                        !draft_players_valid) begin
                                        config_error_pulse <= 1'b1;
                                    end
                                    if (draft_time_valid) begin
                                        cfg_time     <= draft_time_bin;
                                        cfg_time_bcd <= setup_time_draft;
                                        remaining_time <= draft_time_bin;
                                    end
                                    else if (draft_players_valid) begin
                                        cfg_players <= setup_player_draft;
                                    end
                                    else begin
                                        remaining_time <= cfg_time;
                                    end
                                    state              <= ST_IDLE;
                                    winner_group       <= 4'd0;
                                    setup_edit_active  <= 1'b0;
                                    setup_time_len     <= 2'd0;
                                    setup_time_draft   <= 8'h00;
                                    setup_player_len   <= 1'b0;
                                    setup_player_draft <= 4'h0;
                                end
                                KEY_TIME: begin
                                    if (setup_edit_active && !draft_time_valid &&
                                        !draft_players_valid) begin
                                        config_error_pulse <= 1'b1;
                                    end
                                    if (draft_time_valid) begin
                                        cfg_time     <= draft_time_bin;
                                        cfg_time_bcd <= setup_time_draft;
                                    end
                                    else if (draft_players_valid) begin
                                        cfg_players <= setup_player_draft;
                                    end
                                    setup_field        <= 1'b0;
                                    setup_edit_active  <= 1'b0;
                                    setup_time_len     <= 2'd0;
                                    setup_time_draft   <= 8'h00;
                                    setup_player_len   <= 1'b0;
                                    setup_player_draft <= 4'h0;
                                end
                                KEY_PLAYERS: begin
                                    if (setup_edit_active && !draft_time_valid &&
                                        !draft_players_valid) begin
                                        config_error_pulse <= 1'b1;
                                    end
                                    if (draft_time_valid) begin
                                        cfg_time     <= draft_time_bin;
                                        cfg_time_bcd <= setup_time_draft;
                                    end
                                    else if (draft_players_valid) begin
                                        cfg_players <= setup_player_draft;
                                    end
                                    setup_field        <= 1'b1;
                                    setup_edit_active  <= 1'b0;
                                    setup_time_len     <= 2'd0;
                                    setup_time_draft   <= 8'h00;
                                    setup_player_len   <= 1'b0;
                                    setup_player_draft <= 4'h0;
                                end
                                KEY_DELETE: begin
                                    if (!setup_edit_active) begin
                                        setup_edit_active <= 1'b1;
                                        if (!setup_field) begin
                                            setup_time_draft <= {cfg_time_bcd[7:4], 4'h0};
                                            setup_time_len   <= 2'd1;
                                        end
                                        else begin
                                            setup_player_len   <= 1'b0;
                                            setup_player_draft <= 4'h0;
                                        end
                                    end
                                    else if (!setup_field) begin
                                        if (setup_time_len == 2'd2) begin
                                            setup_time_draft <= {setup_time_draft[7:4], 4'h0};
                                            setup_time_len   <= 2'd1;
                                        end
                                        else begin
                                            setup_time_draft  <= 8'h00;
                                            setup_time_len    <= 2'd0;
                                        end
                                    end
                                    else begin
                                        setup_player_len   <= 1'b0;
                                        setup_player_draft <= 4'h0;
                                    end
                                end
                                default: begin
                                    if (keypad_value <= 5'd9) begin
                                        if (!setup_field) begin
                                            setup_edit_active <= 1'b1;
                                            if (!setup_edit_active ||
                                                (setup_time_len == 2'd0)) begin
                                                setup_time_draft <= {keypad_value[3:0], 4'h0};
                                                setup_time_len   <= 2'd1;
                                            end
                                            else if (setup_time_len == 2'd1) begin
                                                setup_time_draft <= {
                                                    setup_time_draft[7:4],
                                                    keypad_value[3:0]
                                                };
                                                setup_time_len <= 2'd2;
                                            end
                                            else begin
                                                setup_time_draft <= {
                                                    setup_time_draft[3:0],
                                                    keypad_value[3:0]
                                                };
                                                setup_time_len <= 2'd2;
                                            end
                                        end
                                        else begin
                                            setup_edit_active  <= 1'b1;
                                            setup_player_draft <= keypad_value[3:0];
                                            setup_player_len   <= 1'b1;
                                        end
                                    end
                                end
                            endcase
                        end
                    end

                    ST_ARMED: begin
                        if (candidate_group != 4'd0) begin
                            state        <= ST_WINNER;
                            winner_group <= candidate_group;
                        end
                        else if (tick_1s) begin
                            if (remaining_time <= 8'd1) begin
                                remaining_time <= 8'd0;
                                state          <= ST_TIMEOUT;
                            end
                            else begin
                                remaining_time <= remaining_time - 8'd1;
                            end
                        end
                    end

                    ST_WINNER,
                    ST_EARLY,
                    ST_TIMEOUT: begin
                        if (keypad_press && (keypad_value == KEY_SETUP)) begin
                            state              <= ST_SETUP;
                            remaining_time     <= cfg_time;
                            winner_group       <= 4'd0;
                            setup_field        <= 1'b0;
                            setup_edit_active  <= 1'b0;
                            setup_time_len     <= 2'd0;
                            setup_time_draft   <= 8'h00;
                            setup_player_len   <= 1'b0;
                            setup_player_draft <= 4'h0;
                        end
                    end

                    default: begin
                        state <= ST_IDLE;
                    end
                endcase
            end
        end
    end

endmodule
