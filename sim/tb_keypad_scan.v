// Testbench: tb_keypad_scan
// Purpose: Verify matrix scan mapping and debounced key events.
`timescale 1ns / 1ps

module tb_keypad_scan;

    localparam integer CLK_PERIOD = 20;

    reg        clk;
    reg        rst_n;
    reg        tick_1ms;
    wire [3:0] key_row_n;
    wire [3:0] key_col_n;
    wire [4:0] key_value;
    wire       key_press;
    reg  [4:0] pressed_key;
    reg        pressed_valid;
    integer    tick_count;
    integer    pulse_count;
    integer    errors;

    always #(CLK_PERIOD / 2) clk = ~clk;

    assign key_row_n[0] = ~(pressed_valid && (pressed_key == 5'd0)  && !key_col_n[0]) &&
                          ~(pressed_valid && (pressed_key == 5'd4)  && !key_col_n[1]) &&
                          ~(pressed_valid && (pressed_key == 5'd8)  && !key_col_n[2]) &&
                          ~(pressed_valid && (pressed_key == 5'd12) && !key_col_n[3]);
    assign key_row_n[1] = ~(pressed_valid && (pressed_key == 5'd1)  && !key_col_n[0]) &&
                          ~(pressed_valid && (pressed_key == 5'd5)  && !key_col_n[1]) &&
                          ~(pressed_valid && (pressed_key == 5'd9)  && !key_col_n[2]) &&
                          ~(pressed_valid && (pressed_key == 5'd13) && !key_col_n[3]);
    assign key_row_n[2] = ~(pressed_valid && (pressed_key == 5'd2)  && !key_col_n[0]) &&
                          ~(pressed_valid && (pressed_key == 5'd6)  && !key_col_n[1]) &&
                          ~(pressed_valid && (pressed_key == 5'd10) && !key_col_n[2]) &&
                          ~(pressed_valid && (pressed_key == 5'd14) && !key_col_n[3]);
    assign key_row_n[3] = ~(pressed_valid && (pressed_key == 5'd3)  && !key_col_n[0]) &&
                          ~(pressed_valid && (pressed_key == 5'd7)  && !key_col_n[1]) &&
                          ~(pressed_valid && (pressed_key == 5'd11) && !key_col_n[2]) &&
                          ~(pressed_valid && (pressed_key == 5'd15) && !key_col_n[3]);

    keypad_scan #(
        .DEBOUNCE_SAMPLES (2)
    ) dut (
        .clk       (clk),
        .rst_n     (rst_n),
        .tick_1ms  (tick_1ms),
        .key_row_n (key_row_n),
        .key_col_n (key_col_n),
        .key_value (key_value),
        .key_press (key_press)
    );

    always @(posedge clk) begin
        if (!rst_n) begin
            tick_count <= 0;
            tick_1ms   <= 1'b0;
        end
        else begin
            if (tick_count == 1) begin
                tick_count <= 0;
                tick_1ms   <= 1'b1;
            end
            else begin
                tick_count <= tick_count + 1;
                tick_1ms   <= 1'b0;
            end
        end
    end

    always @(posedge clk) begin
        if (key_press) begin
            pulse_count <= pulse_count + 1;
            $display("[PULSE] time=%0t key=%0d", $time, key_value);
        end
    end

    initial begin
        clk           = 1'b0;
        rst_n         = 1'b0;
        tick_1ms      = 1'b0;
        pressed_valid = 1'b0;
        pressed_key   = 5'd16;
        tick_count    = 0;
        pulse_count   = 0;
        errors        = 0;
        #100;
        rst_n = 1'b1;
        #100;

        pressed_key   = 5'd10;
        pressed_valid = 1'b1;
        #1000;

        if ((key_value !== 5'd10) || (pulse_count !== 1)) begin
            errors = errors + 1;
            $display("[FAIL] key_value=%0d pulses=%0d", key_value, pulse_count);
        end
        else begin
            $display("[PASS] key 10 detected");
        end

        pressed_valid = 1'b0;
        #1000;
        if (key_value !== 5'd16) begin
            errors = errors + 1;
            $display("[FAIL] release not detected, key_value=%0d", key_value);
        end
        else begin
            $display("[PASS] release detected");
        end
        if (errors == 0) begin
            $display("SIMULATION PASSED");
        end
        else begin
            $display("SIMULATION FAILED with %0d errors", errors);
        end
        $finish;
    end

endmodule
