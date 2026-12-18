// Testbench: tb_top_quiz_buzzer
// Purpose: Self-checking integration test for the full quiz buzzer design.
`timescale 1ns / 1ps

module tb_top_quiz_buzzer;

    localparam integer CLK_PERIOD              = 20;
    localparam integer KEY_DEBOUNCE_COUNT      = 3;
    localparam integer MS_DIV                  = 2;
    localparam integer TICKS_PER_SECOND        = 4;
    localparam integer BLINK_HALF_MS           = 10;
    localparam integer SEG_SCAN_COUNT          = 4;
    localparam integer KEYPAD_DEBOUNCE_SAMPLES = 2;

    localparam [2:0] ST_IDLE    = 3'd0;
    localparam [2:0] ST_SETUP   = 3'd1;
    localparam [2:0] ST_ARMED   = 3'd2;
    localparam [2:0] ST_WINNER  = 3'd3;
    localparam [2:0] ST_EARLY   = 3'd4;
    localparam [2:0] ST_TIMEOUT = 3'd5;

    reg        sys_clk;
    reg        sys_rst_n;
    reg [7:0]  player_key_n;
    wire [3:0] key_row_n;
    wire [3:0] key_col_n;
    wire [7:0] seg_number;
    wire [3:0] seg_choice;
    wire       beep;
    wire [1:0] led;

    reg        matrix_key_valid;
    reg [4:0]  matrix_key_value;
    integer    errors;
    integer    group_index;

    top_quiz_buzzer #(
        .KEY_DEBOUNCE_COUNT      (KEY_DEBOUNCE_COUNT),
        .MS_DIV                  (MS_DIV),
        .TICKS_PER_SECOND        (TICKS_PER_SECOND),
        .BLINK_HALF_MS           (BLINK_HALF_MS),
        .SEG_SCAN_COUNT          (SEG_SCAN_COUNT),
        .KEYPAD_DEBOUNCE_SAMPLES (KEYPAD_DEBOUNCE_SAMPLES)
    ) dut (
        .sys_clk      (sys_clk),
        .sys_rst_n    (sys_rst_n),
        .player_key_n (player_key_n),
        .key_row_n    (key_row_n),
        .key_col_n    (key_col_n),
        .seg_number   (seg_number),
        .seg_choice   (seg_choice),
        .beep         (beep),
        .led          (led)
    );

    always #(CLK_PERIOD / 2) sys_clk = ~sys_clk;

    // Rows are active-low and respond only when the matching column is driven low.
    assign key_row_n[0] = ~(matrix_key_valid && (matrix_key_value == 5'd0)  && !key_col_n[0]) &&
                          ~(matrix_key_valid && (matrix_key_value == 5'd4)  && !key_col_n[1]) &&
                          ~(matrix_key_valid && (matrix_key_value == 5'd8)  && !key_col_n[2]) &&
                          ~(matrix_key_valid && (matrix_key_value == 5'd12) && !key_col_n[3]);
    assign key_row_n[1] = ~(matrix_key_valid && (matrix_key_value == 5'd1)  && !key_col_n[0]) &&
                          ~(matrix_key_valid && (matrix_key_value == 5'd5)  && !key_col_n[1]) &&
                          ~(matrix_key_valid && (matrix_key_value == 5'd9)  && !key_col_n[2]) &&
                          ~(matrix_key_valid && (matrix_key_value == 5'd13) && !key_col_n[3]);
    assign key_row_n[2] = ~(matrix_key_valid && (matrix_key_value == 5'd2)  && !key_col_n[0]) &&
                          ~(matrix_key_valid && (matrix_key_value == 5'd6)  && !key_col_n[1]) &&
                          ~(matrix_key_valid && (matrix_key_value == 5'd10) && !key_col_n[2]) &&
                          ~(matrix_key_valid && (matrix_key_value == 5'd14) && !key_col_n[3]);
    assign key_row_n[3] = ~(matrix_key_valid && (matrix_key_value == 5'd3)  && !key_col_n[0]) &&
                          ~(matrix_key_valid && (matrix_key_value == 5'd7)  && !key_col_n[1]) &&
                          ~(matrix_key_valid && (matrix_key_value == 5'd11) && !key_col_n[2]) &&
                          ~(matrix_key_valid && (matrix_key_value == 5'd15) && !key_col_n[3]);

    task fail;
        input [8*100-1:0] message;
        begin
            errors = errors + 1;
            $display("[FAIL] %0t ns: %0s", $time, message);
        end
    endtask

    task expect_state;
        input [2:0] expected_state;
        input [8*100-1:0] label;
        begin
            if (dut.u_quiz_controller.state !== expected_state) begin
                errors = errors + 1;
                $display("[FAIL] %0t ns: %0s state=%0d expected=%0d",
                         $time, label, dut.u_quiz_controller.state, expected_state);
            end
            else begin
                $display("[PASS] %0t ns: %0s state=%0d", $time, label, expected_state);
            end
        end
    endtask

    task expect_display;
        input [15:0] expected_value;
        input [8*100-1:0] label;
        begin
            if (dut.seg_number_in !== expected_value) begin
                errors = errors + 1;
                $display("[FAIL] %0t ns: %0s display=%h expected=%h",
                         $time, label, dut.seg_number_in, expected_value);
            end
            else begin
                $display("[PASS] %0t ns: %0s display=%h", $time, label, expected_value);
            end
        end
    endtask

    task press_matrix_key;
        input [4:0] key_number;
        begin
            matrix_key_value = key_number;
            matrix_key_valid = 1'b1;
            #2000;
            matrix_key_valid = 1'b0;
            #2000;
        end
    endtask

    task press_player;
        input integer index;
        begin
            player_key_n[index] = 1'b0;
            #200;
            player_key_n[index] = 1'b1;
            #200;
        end
    endtask

    task reset_system;
        begin
            sys_rst_n = 1'b0;
            #200;
            sys_rst_n = 1'b1;
            #300;
        end
    endtask

    initial begin
        sys_clk          = 1'b0;
        sys_rst_n        = 1'b0;
        player_key_n     = 8'hFF;
        matrix_key_valid = 1'b0;
        matrix_key_value = 5'd16;
        errors           = 0;

        #200;
        sys_rst_n = 1'b1;
        #500;

        $display("[STEP 1] default display and idle state");
        expect_state(ST_IDLE, "default");
        expect_display(16'h3000, "default");

        $display("[STEP 2] enter setup and overflow time input 1,8,9");
        press_matrix_key(5'd10);
        expect_state(ST_SETUP, "enter setup");
        press_matrix_key(5'd13);
        press_matrix_key(5'd1);
        press_matrix_key(5'd8);
        press_matrix_key(5'd9);
        expect_display(16'h8908, "time draft 89");

        $display("[STEP 3] Key15 deletes the lowest digit");
        press_matrix_key(5'd15);
        expect_display(16'h8008, "time draft after delete");
        press_matrix_key(5'd15);
        expect_display(16'h0008, "time draft cleared");
        if (dut.seg_blank[3:2] !== 2'b11) begin
            fail("cleared time field is not blank");
        end
        press_matrix_key(5'd15);
        expect_display(16'h0008, "cleared time remains blank");
        press_matrix_key(5'd8);
        expect_display(16'h8008, "new time entry after clear");
        press_matrix_key(5'd9);
        expect_display(16'h8908, "time draft restored");

        $display("[STEP 4] leave setup and commit 89 seconds");
        press_matrix_key(5'd10);
        expect_state(ST_IDLE, "time committed");
        expect_display(16'h8900, "committed time");

        $display("[STEP 5] invalid player count is rejected");
        press_matrix_key(5'd10);
        press_matrix_key(5'd14);
        press_matrix_key(5'd9);
        press_matrix_key(5'd10);
        expect_state(ST_IDLE, "invalid players exit");
        if (dut.u_quiz_controller.cfg_players !== 4'd8) begin
            fail("invalid player count changed config");
        end
        else begin
            $display("[PASS] invalid player count retained 8");
        end

        $display("[STEP 6] valid player count is committed");
        press_matrix_key(5'd10);
        press_matrix_key(5'd14);
        press_matrix_key(5'd4);
        press_matrix_key(5'd10);
        if (dut.u_quiz_controller.cfg_players !== 4'd4) begin
            fail("valid player count not committed");
        end
        else begin
            $display("[PASS] player count committed to 4");
        end
        expect_display(16'h8900, "player count committed");

        $display("[STEP 7] early press shows EE and group");
        press_player(1);
        expect_state(ST_EARLY, "early press");
        if (dut.u_quiz_controller.winner_group !== 4'd2) begin
            fail("early group mismatch");
        end
        expect_display(16'hEE02, "early display");
        #200;
        if (!beep) begin
            fail("early alarm beep not active");
        end

        $display("[STEP 8] host reset clears early state");
        press_matrix_key(5'd11);
        expect_state(ST_IDLE, "host reset");
        if (dut.u_quiz_controller.winner_group !== 4'd0) begin
            fail("winner group not cleared");
        end

        $display("[STEP 9] start and reject Key10 while armed");
        press_matrix_key(5'd12);
        expect_state(ST_ARMED, "start");
        press_matrix_key(5'd10);
        expect_state(ST_ARMED, "Key10 ignored while armed");

        $display("[STEP 10] first valid player wins");
        #500;
        press_player(2);
        expect_state(ST_WINNER, "player 3 wins");
        if (dut.u_quiz_controller.winner_group !== 4'd3) begin
            fail("winner group mismatch");
        end
        if (dut.seg_number_in[7:0] !== 8'h03) begin
            fail("winner display group mismatch");
        end

        $display("[STEP 11] host reset and reject group above configured count");
        press_matrix_key(5'd11);
        press_matrix_key(5'd12);
        press_player(4);
        expect_state(ST_ARMED, "group 5 ignored when count is 4");
        press_player(1);
        expect_state(ST_WINNER, "group 2 accepted");

        $display("[STEP 12] same-cycle simultaneous keys use lower group");
        press_matrix_key(5'd11);
        press_matrix_key(5'd12);
        player_key_n[1] = 1'b0;
        player_key_n[2] = 1'b0;
        #200;
        player_key_n[1] = 1'b1;
        player_key_n[2] = 1'b1;
        #300;
        expect_state(ST_WINNER, "simultaneous keys");
        if (dut.u_quiz_controller.winner_group !== 4'd2) begin
            fail("simultaneous priority should choose group 2");
        end

        $display("[STEP 13] all eight contestant input mappings");
        press_matrix_key(5'd11);
        press_matrix_key(5'd10);
        press_matrix_key(5'd14);
        press_matrix_key(5'd8);
        press_matrix_key(5'd10);
        for (group_index = 0; group_index < 8; group_index = group_index + 1) begin
            press_matrix_key(5'd11);
            press_matrix_key(5'd12);
            press_player(group_index);
            expect_state(ST_WINNER, "group mapping");
            if (dut.u_quiz_controller.winner_group !== (group_index + 1)) begin
                errors = errors + 1;
                $display("[FAIL] group mapping index=%0d winner=%0d",
                         group_index, dut.u_quiz_controller.winner_group);
            end
        end

        $display("[STEP 14] upper time bound and lower player bound");
        press_matrix_key(5'd11);
        press_matrix_key(5'd10);
        press_matrix_key(5'd13);
        press_matrix_key(5'd9);
        press_matrix_key(5'd9);
        press_matrix_key(5'd14);
        press_matrix_key(5'd2);
        press_matrix_key(5'd10);
        if ((dut.u_quiz_controller.cfg_time !== 8'd99) ||
            (dut.u_quiz_controller.cfg_players !== 4'd2)) begin
            errors = errors + 1;
            $display("[FAIL] boundary config time=%0d players=%0d",
                     dut.u_quiz_controller.cfg_time,
                     dut.u_quiz_controller.cfg_players);
        end
        press_matrix_key(5'd12);
        press_player(2);
        expect_state(ST_ARMED, "group 3 ignored with 2 players");
        press_player(1);
        expect_state(ST_WINNER, "group 2 accepted with 2 players");

        $display("[STEP 15] timeout state");
        press_matrix_key(5'd11);
        press_matrix_key(5'd10);
        press_matrix_key(5'd13);
        press_matrix_key(5'd1);
        press_matrix_key(5'd0);
        press_matrix_key(5'd10);
        if (dut.u_quiz_controller.cfg_time !== 8'd10) begin
            fail("time did not commit to 10 seconds");
        end
        press_matrix_key(5'd12);
        wait (dut.u_quiz_controller.state == ST_TIMEOUT);
        expect_state(ST_TIMEOUT, "timeout");
        expect_display(16'h0000, "timeout display");
        #200;
        if (!beep) begin
            fail("timeout alarm beep not active");
        end

        $display("[STEP 16] final reset returns to configured idle display");
        press_matrix_key(5'd11);
        expect_state(ST_IDLE, "final reset");
        expect_display(16'h1000, "final idle display");

        if (errors == 0) begin
            $display("SIMULATION PASSED");
        end
        else begin
            $display("SIMULATION FAILED with %0d error(s)", errors);
        end
        $finish;
    end

    initial begin
        #2_000_000;
        $display("SIMULATION FAILED: timeout");
        $finish;
    end

endmodule
