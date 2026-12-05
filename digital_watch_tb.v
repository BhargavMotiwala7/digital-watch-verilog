// -----------------------------------------------------------------------------
// Testbench   : digital_watch_tb
// Description : Demonstration testbench. Runs the watch through one complete
//               24-hour cycle and prints the time at every :00 and :59 second.
//               CLK_FREQ is overridden to 10 so that one watch-second takes
//               10 clock cycles x 10 ns = 100 ns of simulation time.
//               24 hours = 86,400 s x 100 ns = 8,640,000 ns.
// -----------------------------------------------------------------------------
`timescale 1ns / 1ps

module digital_watch_tb;

    reg clk;
    reg rst;

    wire [5:0] seconds;
    wire [5:0] minutes;
    wire [4:0] hours;

    integer total_seconds;

    digital_watch #(
        .CLK_FREQ(10)
    ) dut (
        .clk(clk),
        .rst(rst),
        .seconds(seconds),
        .minutes(minutes),
        .hours(hours)
    );

    // 100 MHz clock: toggles every 5 ns, period 10 ns
    always #5 clk = ~clk;

    initial begin
        $dumpfile("digital_watch_tb.vcd");
        $dumpvars(0, digital_watch_tb);

        clk = 0;
        rst = 1;

        #20;
        rst = 0;

        #8640000;

        $display("\n================================");
        $display("24-HOUR SIMULATION COMPLETED");
        $display("Final Watch Time: %02d:%02d:%02d",
                 hours, minutes, seconds);
        $display("================================");

        $finish;
    end

    always @(seconds) begin
        if (!rst) begin
            total_seconds = (hours * 3600) +
                            (minutes * 60) +
                            seconds;

            if (seconds == 0 || seconds == 59)
                $display("Watch Time: %02d:%02d:%02d",
                         hours, minutes, seconds);
        end
    end

endmodule
