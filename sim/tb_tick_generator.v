// Testbench: tb_tick_generator
// Purpose: Verify 1 ms, 1 s and blink timing pulse counts.
`timescale 1ns / 1ps

module tb_tick_generator;

    localparam integer CLK_PERIOD = 20;
    localparam integer MS_DIV = 2;
    localparam integer TICKS_PER_SECOND = 3;
    localparam integer BLINK_HALF_MS = 2;

    reg  clk;
    reg  rst_n;
    wire tick_1ms;
    wire tick_1s;
    wire blink_2hz;
    integer ms_count;
    integer sec_count;
    integer blink_changes;
    integer errors;
    reg blink_n_prev;

    always #(CLK_PERIOD / 2) clk = ~clk;

    always @(posedge clk) begin
        if (!rst_n) begin
            ms_count      <= 0;
            sec_count     <= 0;
            blink_changes <= 0;
        end
        else begin
            if (tick_1ms) begin
                ms_count <= ms_count + 1;
            end
            if (tick_1s) begin
                sec_count <= sec_count + 1;
            end
            blink_changes <= blink_n_prev != blink_2hz ?
                             blink_changes + 1 :
                             blink_changes;
        end
    end

    always @(posedge clk) begin
        if (!rst_n) begin
            blink_n_prev <= 1'b0;
        end
        else begin
            blink_n_prev <= blink_2hz;
        end
    end

    tick_generator #(
        .MS_DIV           (MS_DIV),
        .TICKS_PER_SECOND (TICKS_PER_SECOND),
        .BLINK_HALF_MS    (BLINK_HALF_MS)
    ) dut (
        .clk       (clk),
        .rst_n     (rst_n),
        .tick_1ms  (tick_1ms),
        .tick_1s   (tick_1s),
        .blink_2hz (blink_2hz)
    );

    initial begin
        clk           = 1'b0;
        rst_n         = 1'b0;
        blink_n_prev  = 1'b0;
        errors        = 0;

        #100;
        rst_n = 1'b1;
        #260;

        if (ms_count !== 6) begin
            errors = errors + 1;
            $display("[FAIL] tick_1ms count=%0d expected 6", ms_count);
        end
        else begin
            $display("[PASS] tick_1ms count=%0d", ms_count);
        end

        if (sec_count !== 2) begin
            errors = errors + 1;
            $display("[FAIL] tick_1s count=%0d expected 2", sec_count);
        end
        else begin
            $display("[PASS] tick_1s count=%0d", sec_count);
        end

        if (blink_changes !== 3) begin
            errors = errors + 1;
            $display("[FAIL] blink changes=%0d expected 3", blink_changes);
        end
        else begin
            $display("[PASS] blink changes=%0d", blink_changes);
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
