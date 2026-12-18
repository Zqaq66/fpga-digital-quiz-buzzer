// Module: keypad_scan
// Purpose: Scan a 4x4 active-low matrix and debounce stable key events.
`timescale 1ns / 1ps

module keypad_scan #(
    parameter integer DEBOUNCE_SAMPLES = 4
) (
    input  wire       clk,
    input  wire       rst_n,
    input  wire       tick_1ms,
    input  wire [3:0] key_row_n,
    output reg  [3:0] key_col_n,
    output reg  [4:0] key_value,
    output reg        key_press
);

    localparam [4:0] NO_KEY = 5'd16;

    reg [2:0]  scan_step;
    reg        scanning;
    reg [4:0]  scan_key;
    reg        sample_done;
    reg [4:0]  raw_key;
    reg [15:0] stable_samples;

    always @(posedge clk) begin
        if (!rst_n) begin
            scanning       <= 1'b0;
            scan_step      <= 3'd0;
            scan_key       <= NO_KEY;
            sample_done    <= 1'b0;
            raw_key        <= NO_KEY;
            stable_samples <= 16'd0;
            key_value      <= NO_KEY;
            key_press      <= 1'b0;
            key_col_n      <= 4'b1111;
        end
        else begin
            sample_done <= 1'b0;
            key_press   <= 1'b0;

            if (!scanning) begin
                key_col_n <= 4'b1111;
                if (tick_1ms) begin
                    scanning  <= 1'b1;
                    scan_step <= 3'd0;
                    scan_key  <= NO_KEY;
                end
            end
            else if (tick_1ms) begin
                case (scan_step)
                    3'd0: begin
                        key_col_n <= 4'b1110;
                        scan_step <= 3'd1;
                    end
                    3'd1: begin
                        if (!key_row_n[0]) begin
                            scan_key <= 5'd0;
                        end
                        else if (!key_row_n[1]) begin
                            scan_key <= 5'd1;
                        end
                        else if (!key_row_n[2]) begin
                            scan_key <= 5'd2;
                        end
                        else if (!key_row_n[3]) begin
                            scan_key <= 5'd3;
                        end
                        key_col_n <= 4'b1101;
                        scan_step <= 3'd2;
                    end
                    3'd2: begin
                        if (!key_row_n[0]) begin
                            scan_key <= 5'd4;
                        end
                        else if (!key_row_n[1]) begin
                            scan_key <= 5'd5;
                        end
                        else if (!key_row_n[2]) begin
                            scan_key <= 5'd6;
                        end
                        else if (!key_row_n[3]) begin
                            scan_key <= 5'd7;
                        end
                        key_col_n <= 4'b1011;
                        scan_step <= 3'd3;
                    end
                    3'd3: begin
                        if (!key_row_n[0]) begin
                            scan_key <= 5'd8;
                        end
                        else if (!key_row_n[1]) begin
                            scan_key <= 5'd9;
                        end
                        else if (!key_row_n[2]) begin
                            scan_key <= 5'd10;
                        end
                        else if (!key_row_n[3]) begin
                            scan_key <= 5'd11;
                        end
                        key_col_n <= 4'b0111;
                        scan_step <= 3'd4;
                    end
                    3'd4: begin
                        if (!key_row_n[0]) begin
                            scan_key <= 5'd12;
                        end
                        else if (!key_row_n[1]) begin
                            scan_key <= 5'd13;
                        end
                        else if (!key_row_n[2]) begin
                            scan_key <= 5'd14;
                        end
                        else if (!key_row_n[3]) begin
                            scan_key <= 5'd15;
                        end
                        key_col_n  <= 4'b1111;
                        scanning   <= 1'b0;
                        sample_done <= 1'b1;
                    end
                    default: begin
                        key_col_n <= 4'b1111;
                        scanning  <= 1'b0;
                    end
                endcase
            end

            if (sample_done) begin
                if (scan_key == raw_key) begin
                    if (stable_samples != 16'hFFFF) begin
                        stable_samples <= stable_samples + 16'd1;
                    end
                end
                else begin
                    raw_key        <= scan_key;
                    stable_samples <= 16'd1;
                end

                if ((scan_key == raw_key) &&
                    (stable_samples + 16'd1 >= DEBOUNCE_SAMPLES)) begin
                    if ((key_value == NO_KEY) && (scan_key != NO_KEY)) begin
                        key_value <= scan_key;
                        key_press <= 1'b1;
                    end
                    else if (scan_key == NO_KEY) begin
                        key_value <= NO_KEY;
                    end
                    else if (scan_key != key_value) begin
                        key_value <= scan_key;
                    end
                end
            end
        end
    end

endmodule
