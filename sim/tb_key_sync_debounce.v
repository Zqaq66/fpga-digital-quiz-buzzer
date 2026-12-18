// Testbench: tb_key_sync_debounce
// Purpose: Verify active-low synchronization and one-shot debounced output.
`timescale 1ns / 1ps

module tb_key_sync_debounce;

    localparam integer CLK_PERIOD = 20;
    localparam integer CNT_MAX = 3;

    reg  clk;
    reg  rst_n;
    reg  key_in;
    wire key_stable;
    wire key_pressed_pulse;
    integer pulse_count;
    integer errors;

    always #(CLK_PERIOD / 2) clk = ~clk;

    always @(posedge clk) begin
        if (key_pressed_pulse) begin
            pulse_count <= pulse_count + 1;
        end
    end

    key_sync_debounce #(
        .CNT_MAX (CNT_MAX)
    ) dut (
        .clk               (clk),
        .rst_n             (rst_n),
        .key_in            (key_in),
        .key_stable        (key_stable),
        .key_pressed_pulse (key_pressed_pulse)
    );

    initial begin
        clk         = 1'b0;
        rst_n       = 1'b0;
        key_in      = 1'b1;
        pulse_count = 0;
        errors      = 0;

        #100;
        rst_n = 1'b1;
        #100;

        key_in = 1'b0;
        #40;
        key_in = 1'b1;
        #40;
        key_in = 1'b0;
        #200;

        if (key_stable !== 1'b0) begin
            errors = errors + 1;
            $display("[FAIL] key_stable=%b expected 0", key_stable);
        end
        if (pulse_count !== 1) begin
            errors = errors + 1;
            $display("[FAIL] pulse_count=%0d expected 1", pulse_count);
        end

        #200;
        if (pulse_count !== 1) begin
            errors = errors + 1;
            $display("[FAIL] repeated pulse while held");
        end

        key_in = 1'b1;
        #200;
        if (key_stable !== 1'b1) begin
            errors = errors + 1;
            $display("[FAIL] release not synchronized");
        end
        if (pulse_count !== 1) begin
            errors = errors + 1;
            $display("[FAIL] release generated a press pulse");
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
