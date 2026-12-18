// Testbench: tb_alert_generator
// Purpose: Verify repeated alarms, LED frequencies and reset behavior.
`timescale 1ns / 1ps

module tb_alert_generator;

    localparam integer CLK_PERIOD = 20;
    localparam [2:0] ST_IDLE    = 3'd0;
    localparam [2:0] ST_SETUP   = 3'd1;
    localparam [2:0] ST_ARMED   = 3'd2;
    localparam [2:0] ST_WINNER  = 3'd3;
    localparam [2:0] ST_EARLY   = 3'd4;
    localparam [2:0] ST_TIMEOUT = 3'd5;

    reg        clk;
    reg        rst_n;
    reg        tick_1ms;
    reg  [2:0] state;
    reg        config_error_pulse;
    wire       beep;
    wire [1:0] led;
    reg        led0_prev;
    integer    early_rising_edges;
    integer    timeout_rising_edges;
    integer    tick_counter;
    integer    errors;

    always #(CLK_PERIOD / 2) clk = ~clk;

    always @(posedge clk) begin
        if (!rst_n) begin
            tick_counter <= 0;
            tick_1ms     <= 1'b0;
        end
        else begin
            if (tick_counter == 1) begin
                tick_counter <= 0;
                tick_1ms     <= 1'b1;
            end
            else begin
                tick_counter <= tick_counter + 1;
                tick_1ms     <= 1'b0;
            end
        end
    end

    always @(posedge clk) begin
        if (!rst_n) begin
            led0_prev            <= 1'b0;
            early_rising_edges   <= 0;
            timeout_rising_edges <= 0;
        end
        else begin
            led0_prev <= led[0];
            if (led[0] && !led0_prev) begin
                if (state == ST_EARLY) begin
                    early_rising_edges <= early_rising_edges + 1;
                end
                if (state == ST_TIMEOUT) begin
                    timeout_rising_edges <= timeout_rising_edges + 1;
                end
            end
        end
    end

    task wait_ms;
        input integer milliseconds;
        integer i;
        begin
            for (i = 0; i < milliseconds; i = i + 1) begin
                @(posedge tick_1ms);
            end
        end
    endtask

    alert_generator dut (
        .clk                (clk),
        .rst_n              (rst_n),
        .tick_1ms           (tick_1ms),
        .state              (state),
        .config_error_pulse (config_error_pulse),
        .beep               (beep),
        .led                (led)
    );

    initial begin
        clk                = 1'b0;
        rst_n              = 1'b0;
        tick_1ms           = 1'b0;
        state              = ST_IDLE;
        config_error_pulse = 1'b0;
        tick_counter       = 0;
        errors             = 0;

        #100;
        rst_n = 1'b1;
        #100;

        state = ST_WINNER;
        wait_ms(4);
        if (!beep) begin
            errors = errors + 1;
            $display("[FAIL] first winner beep not active");
        end
        wait_ms(220);
        if (beep) begin
            errors = errors + 1;
            $display("[FAIL] winner beep did not stop");
        end

        state = ST_IDLE;
        #100;
        state = ST_WINNER;
        wait_ms(4);
        if (!beep) begin
            errors = errors + 1;
            $display("[FAIL] repeated winner beep was not re-armed");
        end

        state = ST_IDLE;
        #100;
        state = ST_EARLY;
        early_rising_edges = 0;
        wait_ms(1000);
        if ((early_rising_edges < 4) || (early_rising_edges > 6)) begin
            errors = errors + 1;
            $display("[FAIL] early LED rising edges=%0d expected about 5",
                     early_rising_edges);
        end

        state = ST_IDLE;
        #100;
        state = ST_TIMEOUT;
        timeout_rising_edges = 0;
        wait_ms(1000);
        if ((timeout_rising_edges < 1) || (timeout_rising_edges > 3)) begin
            errors = errors + 1;
            $display("[FAIL] timeout LED rising edges=%0d expected about 2",
                     timeout_rising_edges);
        end

        state = ST_IDLE;
        #100;
        if (beep || (led != 2'b00)) begin
            errors = errors + 1;
            $display("[FAIL] reset state did not clear alarm outputs");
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
