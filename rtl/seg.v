// Module: seg
// Purpose: Scan four common-cathode digits at approximately 1 ms per digit.
`timescale 1ns / 1ps

module seg #(
    parameter integer CNT_WAIT_MAX = 50_000
) (
    input  wire        clk,
    input  wire        rst_n,
    input  wire [15:0] seg_number_in,
    input  wire [3:0]  seg_blank,
    output wire [7:0]  seg_number,
    output reg  [3:0]  seg_choice
);

    localparam [7:0] SEG_0 = 8'b1100_0000;
    localparam [7:0] SEG_1 = 8'b1111_1001;
    localparam [7:0] SEG_2 = 8'b1010_0100;
    localparam [7:0] SEG_3 = 8'b1011_0000;
    localparam [7:0] SEG_4 = 8'b1001_1001;
    localparam [7:0] SEG_5 = 8'b1001_0010;
    localparam [7:0] SEG_6 = 8'b1000_0010;
    localparam [7:0] SEG_7 = 8'b1111_1000;
    localparam [7:0] SEG_8 = 8'b1000_0000;
    localparam [7:0] SEG_9 = 8'b1001_0000;
    localparam [7:0] SEG_A = 8'b1000_1000;
    localparam [7:0] SEG_B = 8'b1000_0011;
    localparam [7:0] SEG_C = 8'b1100_0110;
    localparam [7:0] SEG_D = 8'b1010_0001;
    localparam [7:0] SEG_E = 8'b1000_0110;
    localparam [7:0] SEG_F = 8'b1000_1110;
    reg [31:0] wait_cnt;
    reg        scan_tick;
    reg [1:0]  scan_index;
    reg [3:0]  active_digit;
    reg        active_blank;
    wire [7:0] segment_code;

    function [7:0] decode_segment;
        input [3:0] digit;
        begin
            case (digit)
                4'h0:    decode_segment = SEG_0;
                4'h1:    decode_segment = SEG_1;
                4'h2:    decode_segment = SEG_2;
                4'h3:    decode_segment = SEG_3;
                4'h4:    decode_segment = SEG_4;
                4'h5:    decode_segment = SEG_5;
                4'h6:    decode_segment = SEG_6;
                4'h7:    decode_segment = SEG_7;
                4'h8:    decode_segment = SEG_8;
                4'h9:    decode_segment = SEG_9;
                4'hA:    decode_segment = SEG_A;
                4'hB:    decode_segment = SEG_B;
                4'hC:    decode_segment = SEG_C;
                4'hD:    decode_segment = SEG_D;
                4'hE:    decode_segment = SEG_E;
                default: decode_segment = SEG_F;
            endcase
        end
    endfunction

    assign segment_code = decode_segment(active_digit);

    always @(posedge clk) begin
        if (!rst_n) begin
            wait_cnt  <= 32'd0;
            scan_tick <= 1'b0;
        end
        else begin
            scan_tick <= 1'b0;
            if (wait_cnt == (CNT_WAIT_MAX - 1)) begin
                wait_cnt  <= 32'd0;
                scan_tick <= 1'b1;
            end
            else begin
                wait_cnt <= wait_cnt + 32'd1;
            end
        end
    end

    always @(posedge clk) begin
        if (!rst_n) begin
            scan_index  <= 2'd0;
            active_digit <= 4'h0;
            active_blank <= 1'b0;
            seg_choice   <= 4'b0001;
        end
        else if (scan_tick) begin
            scan_index <= scan_index + 2'd1;
            case (scan_index)
                2'd0: begin
                    active_digit <= seg_number_in[3:0];
                    active_blank <= seg_blank[0];
                    seg_choice   <= 4'b0001;
                end
                2'd1: begin
                    active_digit <= seg_number_in[7:4];
                    active_blank <= seg_blank[1];
                    seg_choice   <= 4'b0010;
                end
                2'd2: begin
                    active_digit <= seg_number_in[11:8];
                    active_blank <= seg_blank[2];
                    seg_choice   <= 4'b0100;
                end
                default: begin
                    active_digit <= seg_number_in[15:12];
                    active_blank <= seg_blank[3];
                    seg_choice   <= 4'b1000;
                end
            endcase
        end
    end

    assign seg_number = active_blank ? 8'h00 : ~segment_code;

endmodule
