// Module: key_sync_debounce
// Purpose: Synchronize one active-low key and emit one pulse after debounce.
`timescale 1ns / 1ps

module key_sync_debounce #(
    parameter integer CNT_MAX = 1_000_000
) (
    input  wire clk,
    input  wire rst_n,
    input  wire key_in,
    output reg  key_stable,
    output reg  key_pressed_pulse
);

    reg [1:0]  sync_reg;
    reg [31:0] debounce_cnt;
    wire       sync_changed;

    assign sync_changed = sync_reg[1] ^ sync_reg[0];

    always @(posedge clk) begin
        if (!rst_n) begin
            sync_reg          <= 2'b11;
            debounce_cnt       <= 32'd0;
            key_stable        <= 1'b1;
            key_pressed_pulse <= 1'b0;
        end
        else begin
            sync_reg          <= {sync_reg[0], key_in};
            key_pressed_pulse <= 1'b0;

            if (sync_changed) begin
                debounce_cnt <= CNT_MAX;
            end
            else if (debounce_cnt != 32'd0) begin
                debounce_cnt <= debounce_cnt - 32'd1;
            end

            if (!sync_changed && (debounce_cnt == 32'd1)) begin
                if (!sync_reg[1] && key_stable) begin
                    key_pressed_pulse <= 1'b1;
                end
                key_stable <= sync_reg[1];
            end
        end
    end

endmodule
