// Module: tick_generator
// Purpose: Generate 1 ms, 1 s and 2 Hz timing references.
`timescale 1ns / 1ps

module tick_generator #(
    parameter integer MS_DIV           = 50_000,
    parameter integer TICKS_PER_SECOND = 1_000,
    parameter integer BLINK_HALF_MS    = 250
) (
    input  wire clk,
    input  wire rst_n,
    output reg  tick_1ms,
    output reg  tick_1s,
    output reg  blink_2hz
);

    reg [31:0] ms_div_cnt;
    reg [31:0] second_cnt;
    reg [31:0] blink_cnt;

    always @(posedge clk) begin
        if (!rst_n) begin
            ms_div_cnt <= 32'd0;
            second_cnt <= 32'd0;
            blink_cnt  <= 32'd0;
            tick_1ms   <= 1'b0;
            tick_1s    <= 1'b0;
            blink_2hz  <= 1'b0;
        end
        else begin
            tick_1ms <= 1'b0;
            tick_1s  <= 1'b0;

            if (ms_div_cnt == (MS_DIV - 1)) begin
                ms_div_cnt <= 32'd0;
                tick_1ms   <= 1'b1;

                if (second_cnt == (TICKS_PER_SECOND - 1)) begin
                    second_cnt <= 32'd0;
                    tick_1s    <= 1'b1;
                end
                else begin
                    second_cnt <= second_cnt + 32'd1;
                end

                if (blink_cnt == (BLINK_HALF_MS - 1)) begin
                    blink_cnt <= 32'd0;
                    blink_2hz <= ~blink_2hz;
                end
                else begin
                    blink_cnt <= blink_cnt + 32'd1;
                end
            end
            else begin
                ms_div_cnt <= ms_div_cnt + 32'd1;
            end
        end
    end

endmodule
