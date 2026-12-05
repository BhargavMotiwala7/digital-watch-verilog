// -----------------------------------------------------------------------------
// Testbench   : digital_watch_selfcheck_tb
// Description : Self-checking testbench for digital_watch.
//               The testbench keeps its own reference model (a plain count of
//               clock cycles since reset) and compares the watch outputs with
//               the expected hours/minutes/seconds on EVERY clock cycle.
//
//               Test 1 : outputs are 00:00:00 while reset is held
//               Test 2 : full 24-hour run, checked every clock cycle,
//                        with the key rollovers reported:
//                          00:00:59 -> 00:01:00   (seconds to minutes)
//                          00:59:59 -> 01:00:00   (minutes to hours)
//                          12:59:59 -> 13:00:00   (24-hour format, no 12h wrap)
//                          23:59:59 -> 00:00:00   (end of day)
//               Test 3 : asynchronous reset applied in the middle of a run,
//                        away from any clock edge
//               Test 4 : watch restarts from 00:00:00 after reset is released
//
//               The simulation ends with a PASS / FAIL summary.
// -----------------------------------------------------------------------------
`timescale 1ns / 1ps

module digital_watch_selfcheck_tb;

    localparam CLK_FREQ_TB     = 10;      // clock cycles per watch-second
    localparam SECONDS_PER_DAY = 86400;

    reg clk;
    reg rst;

    wire [5:0] seconds;
    wire [5:0] minutes;
    wire [4:0] hours;

    // Reference model and bookkeeping
    integer cycle_count;                  // clock cycles since reset released
    integer exp_total, exp_h, exp_m, exp_s;
    integer prev_total, prev_h, prev_m, prev_s;
    integer checks;
    integer errors;
    integer rollovers_seen;
    reg [3:0] rollover_done;              // one flag per key rollover point
    integer   rollover_id;

    digital_watch #(
        .CLK_FREQ(CLK_FREQ_TB)
    ) dut (
        .clk(clk),
        .rst(rst),
        .seconds(seconds),
        .minutes(minutes),
        .hours(hours)
    );

    // 100 MHz clock: period 10 ns
    always #5 clk = ~clk;

    // -------------------------------------------------------------------------
    // Reference model: count rising clock edges while reset is low
    // -------------------------------------------------------------------------
    always @(posedge clk or posedge rst) begin
        if (rst)
            cycle_count = 0;
        else
            cycle_count = cycle_count + 1;
    end

    // -------------------------------------------------------------------------
    // Checker: compare DUT outputs with the reference on every falling edge
    // (outputs change on the rising edge, so they are stable here)
    // -------------------------------------------------------------------------
    always @(negedge clk) begin
        if (!rst) begin
            exp_total = (cycle_count / CLK_FREQ_TB) % SECONDS_PER_DAY;
            exp_h     = exp_total / 3600;
            exp_m     = (exp_total % 3600) / 60;
            exp_s     = exp_total % 60;

            checks = checks + 1;

            if (hours !== exp_h || minutes !== exp_m || seconds !== exp_s) begin
                errors = errors + 1;
                if (errors <= 10)
                    $display("ERROR at %0t ns: watch = %0d:%0d:%0d, expected = %0d:%0d:%0d",
                             $time, hours, minutes, seconds, exp_h, exp_m, exp_s);
            end

            // Report the important rollover points (each one once)
            if (exp_total != prev_total) begin
                rollover_id = -1;
                if (exp_total == 60)    rollover_id = 0;   // 00:00:59 -> 00:01:00
                if (exp_total == 3600)  rollover_id = 1;   // 00:59:59 -> 01:00:00
                if (exp_total == 46800) rollover_id = 2;   // 12:59:59 -> 13:00:00
                if (exp_total == 0 && prev_total == SECONDS_PER_DAY - 1)
                                        rollover_id = 3;   // 23:59:59 -> 00:00:00

                if (rollover_id >= 0 && !rollover_done[rollover_id]) begin
                    rollover_done[rollover_id] = 1'b1;
                    rollovers_seen = rollovers_seen + 1;
                    $display("  Rollover %0d%0d:%0d%0d:%0d%0d -> %0d%0d:%0d%0d:%0d%0d      %s",
                             prev_h / 10, prev_h % 10, prev_m / 10, prev_m % 10,
                             prev_s / 10, prev_s % 10,
                             hours / 10, hours % 10, minutes / 10, minutes % 10,
                             seconds / 10, seconds % 10,
                             (hours === exp_h && minutes === exp_m && seconds === exp_s)
                                 ? "PASS" : "FAIL");
                end
                prev_total = exp_total;
            end

            prev_h = hours;
            prev_m = minutes;
            prev_s = seconds;
        end
    end

    // -------------------------------------------------------------------------
    // Helper: check that every register is zero (used for the reset tests)
    // -------------------------------------------------------------------------
    task check_all_zero;
        input [8*40:1] test_name;
        begin
            checks = checks + 1;
            if (hours === 5'd0 && minutes === 6'd0 && seconds === 6'd0 &&
                dut.div_count === 32'd0) begin
                $display("%0s   PASS", test_name);
            end else begin
                errors = errors + 1;
                $display("%0s   FAIL (watch = %0d:%0d:%0d, div_count = %0d)",
                         test_name, hours, minutes, seconds, dut.div_count);
            end
        end
    endtask

    // -------------------------------------------------------------------------
    // Stimulus
    // -------------------------------------------------------------------------
    initial begin
        clk            = 0;
        rst            = 1;
        cycle_count    = 0;
        checks         = 0;
        errors         = 0;
        rollovers_seen = 0;
        rollover_done  = 4'b0000;
        prev_total     = 0;
        prev_h         = 0;
        prev_m         = 0;
        prev_s         = 0;

        $display("\n==============================================");
        $display(" DIGITAL WATCH - SELF-CHECKING TESTBENCH");
        $display("==============================================");

        // ---- Test 1: outputs held at zero during reset ----------------------
        #12;
        check_all_zero("Test 1: reset holds 00:00:00        ");
        #8;
        rst = 0;                                   // released at t = 20 ns

        // ---- Test 2: full 24 hours plus 75 extra seconds --------------------
        $display("Test 2: 24-hour run, checked every clock cycle");
        repeat ((SECONDS_PER_DAY + 75) * CLK_FREQ_TB) @(posedge clk);

        // ---- Test 3: asynchronous reset in the middle of a run --------------
        // The watch now reads 00:01:15. Reset is raised 3 ns after a clock
        // edge and checked 1 ns later, before the next rising edge arrives.
        #3;
        rst = 1;
        #1;
        check_all_zero("Test 3: asynchronous reset mid-run  ");
        #19;
        rst = 0;
        prev_total = 0;

        // ---- Test 4: counting restarts from 00:00:00 ------------------------
        repeat (125 * CLK_FREQ_TB) @(posedge clk);
        @(negedge clk);
        checks = checks + 1;
        if (hours === 5'd0 && minutes === 6'd2 && seconds === 6'd5) begin
            $display("Test 4: restart after reset (00:02:05)   PASS");
        end else begin
            errors = errors + 1;
            $display("Test 4: restart after reset   FAIL (watch = %0d:%0d:%0d)",
                     hours, minutes, seconds);
        end

        // ---- Summary --------------------------------------------------------
        $display("----------------------------------------------");
        $display("Rollover points verified : %0d of 4", rollovers_seen);
        $display("Total checks performed   : %0d", checks);
        $display("Total errors             : %0d", errors);
        if (errors == 0 && rollovers_seen == 4)
            $display("RESULT: ALL TESTS PASSED");
        else
            $display("RESULT: TEST FAILED");
        $display("==============================================\n");

        $finish;
    end

endmodule
