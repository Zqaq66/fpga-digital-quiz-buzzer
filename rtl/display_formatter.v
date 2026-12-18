// Module: display_formatter
// Purpose: Map controller state and drafts to four seven-segment digits.
`timescale 1ns / 1ps

module display_formatter (
    input  wire [2:0] state,
    input  wire [7:0] remaining_time,
    input  wire [3:0] winner_group,
    input  wire [7:0] cfg_time_bcd,
    input  wire [3:0] cfg_players,
    input  wire       setup_field,
    input  wire       setup_edit_active,
    input  wire [1:0] setup_time_len,
    input  wire [7:0] setup_time_draft,
    input  wire       setup_player_len,
    input  wire [3:0] setup_player_draft,
    input  wire       blink_2hz,
    output reg  [15:0] seg_number_in,
    output reg  [3:0]  seg_blank
);

    localparam [2:0] ST_IDLE    = 3'd0;
    localparam [2:0] ST_SETUP   = 3'd1;
    localparam [2:0] ST_ARMED   = 3'd2;
    localparam [2:0] ST_WINNER  = 3'd3;
    localparam [2:0] ST_EARLY   = 3'd4;
    localparam [2:0] ST_TIMEOUT = 3'd5;

    wire [7:0] remaining_bcd;
    wire [7:0] group_bcd;
    wire [7:0] players_bcd;
    wire [7:0] setup_time_value;
    wire [7:0] setup_player_value;

    assign remaining_bcd = bin_to_bcd(remaining_time);
    assign group_bcd     = {4'h0, winner_group};
    assign players_bcd   = {4'h0, cfg_players};
    assign setup_time_value = (!setup_field && setup_edit_active) ?
                              setup_time_draft :
                              cfg_time_bcd;
    assign setup_player_value = (setup_field && setup_edit_active) ?
                                {4'h0, setup_player_draft} :
                                players_bcd;

    function [7:0] bin_to_bcd;
        input [7:0] value;
        integer tens;
        reg [3:0] units;
        begin
            tens = value / 10;
            units = value - (tens * 10);
            bin_to_bcd = {tens[3:0], units};
        end
    endfunction

    always @* begin
        seg_number_in = 16'h0000;
        seg_blank     = 4'b0000;

        if (state == ST_SETUP) begin
            seg_number_in[15:8] = setup_time_value;
            seg_number_in[7:0]  = setup_player_value;

            if (!setup_field) begin
                if (!blink_2hz) begin
                    seg_blank[3:2] = 2'b11;
                end
                if (setup_edit_active && (setup_time_len == 2'd0)) begin
                    seg_blank[3:2] = 2'b11;
                end
                else if (setup_edit_active && (setup_time_len == 2'd1)) begin
                    seg_blank[2] = 1'b1;
                end
            end
            else begin
                if (!blink_2hz) begin
                    seg_blank[1:0] = 2'b11;
                end
                if (setup_edit_active && !setup_player_len) begin
                    seg_blank[1:0] = 2'b11;
                end
                else if (setup_edit_active) begin
                    seg_blank[1] = 1'b1;
                end
            end
        end
        else begin
            case (state)
                ST_IDLE: begin
                    seg_number_in = {cfg_time_bcd, 8'h00};
                end
                ST_ARMED: begin
                    seg_number_in = {remaining_bcd, 8'h00};
                end
                ST_WINNER: begin
                    seg_number_in = {remaining_bcd, group_bcd};
                end
                ST_EARLY: begin
                    seg_number_in = {8'hEE, group_bcd};
                end
                ST_TIMEOUT: begin
                    seg_number_in = {remaining_bcd, 8'h00};
                end
                default: begin
                    seg_number_in = {cfg_time_bcd, 8'h00};
                end
            endcase
        end
    end

endmodule
