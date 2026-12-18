// Module: alert_generator
// Purpose: Generate state-dependent LED and buzzer patterns.
`timescale 1ns / 1ps

module alert_generator (
    input  wire       clk,
    input  wire       rst_n,
    input  wire       tick_1ms,
    input  wire [2:0] state,
    input  wire       config_error_pulse,
    output reg        beep,
    output reg  [1:0] led
);

    localparam [2:0] ST_IDLE    = 3'd0;
    localparam [2:0] ST_SETUP   = 3'd1;
    localparam [2:0] ST_ARMED   = 3'd2;
    localparam [2:0] ST_WINNER  = 3'd3;
    localparam [2:0] ST_EARLY   = 3'd4;
    localparam [2:0] ST_TIMEOUT = 3'd5;

    reg [2:0]  state_prev;
    reg [9:0]  slow_ms;
    reg [10:0] early_ms;
    reg [10:0] timeout_ms;
    reg [7:0]  winner_beep_ms;
    reg [7:0]  error_ms;
    reg [7:0]  led_200ms;
    reg [8:0]  led_500ms;
    wire       state_changed;

    assign state_changed = state != state_prev;

    always @(posedge clk) begin
        if (!rst_n) begin
            state_prev     <= ST_IDLE;
            slow_ms        <= 10'd0;
            early_ms       <= 11'd0;
            timeout_ms     <= 11'd0;
            winner_beep_ms <= 8'd0;
            error_ms       <= 8'd0;
            led_200ms      <= 8'd0;
            led_500ms      <= 9'd0;
            beep           <= 1'b0;
            led            <= 2'b00;
        end
        else begin
            state_prev <= state;

            if (state_changed) begin
                early_ms       <= 11'd0;
                timeout_ms     <= 11'd0;
                winner_beep_ms <= 8'd0;
            end

            if (config_error_pulse) begin
                error_ms <= 8'd200;
            end
            else if ((tick_1ms) && (error_ms != 8'd0)) begin
                error_ms <= error_ms - 8'd1;
            end

            if (tick_1ms) begin
                if (slow_ms == 10'd999) begin
                    slow_ms <= 10'd0;
                end
                else begin
                    slow_ms <= slow_ms + 10'd1;
                end

                if (led_200ms == 8'd199) begin
                    led_200ms <= 8'd0;
                end
                else begin
                    led_200ms <= led_200ms + 8'd1;
                end

                if (led_500ms == 9'd499) begin
                    led_500ms <= 9'd0;
                end
                else begin
                    led_500ms <= led_500ms + 9'd1;
                end

                if (!state_changed) begin
                    if ((state == ST_EARLY) &&
                        (early_ms == 11'd999)) begin
                        early_ms <= 11'd0;
                    end
                    else if (state == ST_EARLY) begin
                        early_ms <= early_ms + 11'd1;
                    end

                    if ((state == ST_TIMEOUT) &&
                        (timeout_ms == 11'd1999)) begin
                        timeout_ms <= 11'd0;
                    end
                    else if (state == ST_TIMEOUT) begin
                        timeout_ms <= timeout_ms + 11'd1;
                    end

                    if ((state == ST_WINNER) &&
                        (winner_beep_ms != 8'd200)) begin
                        winner_beep_ms <= winner_beep_ms + 8'd1;
                    end
                end
            end

            beep <= 1'b0;
            led  <= 2'b00;

            case (state)
                ST_SETUP: begin
                    if (slow_ms < 10'd500) begin
                        led[1] <= 1'b1;
                    end
                end
                ST_ARMED: begin
                    led[1] <= 1'b1;
                end
                ST_WINNER: begin
                    led[1] <= 1'b1;
                    if (winner_beep_ms < 8'd200) begin
                        beep <= 1'b1;
                    end
                end
                ST_EARLY: begin
                    if (led_200ms < 8'd100) begin
                        led[0] <= 1'b1;
                    end
                    if (early_ms < 11'd200) begin
                        beep <= 1'b1;
                    end
                end
                ST_TIMEOUT: begin
                    if (led_500ms < 9'd250) begin
                        led[0] <= 1'b1;
                    end
                    if (timeout_ms < 11'd500) begin
                        beep <= 1'b1;
                    end
                end
                default: begin
                    beep <= 1'b0;
                    led  <= 2'b00;
                end
            endcase

            if (error_ms != 8'd0) begin
                led[1] <= 1'b1;
            end
        end
    end

endmodule
