// Testbench: tb_display_chain
// Purpose: Verify formatter values, blanking and physical segment decoding.
`timescale 1ns / 1ps

module tb_display_chain;

    localparam integer CLK_PERIOD = 20;
    localparam [2:0] ST_SETUP  = 3'd1;
    localparam [2:0] ST_WINNER = 3'd3;
    localparam [2:0] ST_EARLY  = 3'd4;

    reg        clk;
    reg        rst_n;
    reg  [2:0] state;
    reg  [7:0] remaining_time;
    reg  [3:0] winner_group;
    reg  [7:0] cfg_time_bcd;
    reg  [3:0] cfg_players;
    reg        setup_field;
    reg        setup_edit_active;
    reg  [1:0] setup_time_len;
    reg  [7:0] setup_time_draft;
    reg        setup_player_len;
    reg  [3:0] setup_player_draft;
    reg        blink_2hz;
    wire [15:0] seg_number_in;
    wire [3:0]  seg_blank;
    wire [7:0]  seg_number;
    wire [3:0]  seg_choice;
    integer     errors;

    always #(CLK_PERIOD / 2) clk = ~clk;

    display_formatter u_display_formatter (
        .state              (state),
        .remaining_time     (remaining_time),
        .winner_group       (winner_group),
        .cfg_time_bcd       (cfg_time_bcd),
        .cfg_players        (cfg_players),
        .setup_field        (setup_field),
        .setup_edit_active  (setup_edit_active),
        .setup_time_len     (setup_time_len),
        .setup_time_draft   (setup_time_draft),
        .setup_player_len   (setup_player_len),
        .setup_player_draft (setup_player_draft),
        .blink_2hz          (blink_2hz),
        .seg_number_in      (seg_number_in),
        .seg_blank          (seg_blank)
    );

    seg #(
        .CNT_WAIT_MAX (8)
    ) u_seg (
        .clk           (clk),
        .rst_n         (rst_n),
        .seg_number_in (seg_number_in),
        .seg_blank     (seg_blank),
        .seg_number    (seg_number),
        .seg_choice    (seg_choice)
    );

    function [7:0] segment_code;
        input [3:0] digit;
        begin
            case (digit)
                4'h0: segment_code = 8'b1100_0000;
                4'h1: segment_code = 8'b1111_1001;
                4'h2: segment_code = 8'b1010_0100;
                4'h3: segment_code = 8'b1011_0000;
                4'h4: segment_code = 8'b1001_1001;
                4'h5: segment_code = 8'b1001_0010;
                4'h6: segment_code = 8'b1000_0010;
                4'h7: segment_code = 8'b1111_1000;
                4'h8: segment_code = 8'b1000_0000;
                4'h9: segment_code = 8'b1001_0000;
                4'hE: segment_code = 8'b1000_0110;
                default: segment_code = 8'b1000_1110;
            endcase
        end
    endfunction

    task check_digit;
        input [3:0] select;
        input [3:0] digit;
        input       blank;
        integer     timeout;
        reg [7:0]   expected;
        begin
            timeout = 0;
            while ((seg_choice !== select) && (timeout < 100)) begin
                @(negedge clk);
                timeout = timeout + 1;
            end
            #1;
            expected = blank ? 8'h00 : ~segment_code(digit);
            if ((seg_choice !== select) || (seg_number !== expected)) begin
                errors = errors + 1;
                $display("[FAIL] select=%b digit=%h blank=%b output=%h expected=%h active=%h index=%0d tick=%b data=%h rem=%0d",
                         select, digit, blank, seg_number, expected,
                         u_seg.active_digit, u_seg.scan_index, u_seg.scan_tick,
                         seg_number_in, remaining_time);
            end
        end
    endtask

    task check_all_digits;
        input [3:0] digit3;
        input [3:0] digit2;
        input [3:0] digit1;
        input [3:0] digit0;
        input [3:0] blank_mask;
        begin
            check_digit(4'b1000, digit3, blank_mask[3]);
            check_digit(4'b0100, digit2, blank_mask[2]);
            check_digit(4'b0010, digit1, blank_mask[1]);
            check_digit(4'b0001, digit0, blank_mask[0]);
        end
    endtask

    initial begin
        clk                = 1'b0;
        rst_n              = 1'b0;
        state              = ST_WINNER;
        remaining_time     = 8'd18;
        winner_group       = 4'd3;
        cfg_time_bcd       = 8'h30;
        cfg_players        = 4'd8;
        setup_field        = 1'b0;
        setup_edit_active  = 1'b0;
        setup_time_len     = 2'd0;
        setup_time_draft   = 8'h00;
        setup_player_len   = 1'b0;
        setup_player_draft = 4'h0;
        blink_2hz          = 1'b1;
        errors             = 0;

        #100;
        rst_n = 1'b1;
        #100;

        check_all_digits(4'h1, 4'h8, 4'h0, 4'h3, 4'b0000);

        state        = ST_EARLY;
        winner_group = 4'd2;
        check_all_digits(4'hE, 4'hE, 4'h0, 4'h2, 4'b0000);

        state              = ST_SETUP;
        setup_edit_active  = 1'b1;
        setup_time_len     = 2'd1;
        setup_time_draft   = 8'h80;
        blink_2hz          = 1'b1;
        check_all_digits(4'h8, 4'h0, 4'h0, 4'h8, 4'b0100);

        setup_time_len = 2'd0;
        setup_time_draft = 8'h00;
        check_all_digits(4'h0, 4'h0, 4'h0, 4'h8, 4'b1100);

        if (errors == 0) begin
            $display("SIMULATION PASSED");
        end
        else begin
            $display("SIMULATION FAILED with %0d errors", errors);
        end
        $finish;
    end

endmodule
