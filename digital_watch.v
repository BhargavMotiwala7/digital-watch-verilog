// -----------------------------------------------------------------------------
// Module      : digital_watch
// Description : Counting engine of a 24-hour digital watch.
//               A divider counter counts input clock cycles. Each time it
//               reaches CLK_FREQ-1 it produces a one-cycle enable condition
//               that advances the time by one second.
//               seconds : MOD-60 (0..59)
//               minutes : MOD-60 (0..59)
//               hours   : MOD-24 (0..23)
// Clocking    : Single clock domain. No derived 1 Hz clock is generated;
//               the divider acts as a clock enable.
// Reset       : rst is asynchronous and active high.
// Parameter   : CLK_FREQ = input clock cycles per watch-second
//               (100,000,000 for a 100 MHz board clock).
// -----------------------------------------------------------------------------
`timescale 1ns / 1ps

module digital_watch #(
    parameter CLK_FREQ = 100_000_000
)(
    input            clk,
    input            rst,
    output reg [5:0] seconds,
    output reg [5:0] minutes,
    output reg [4:0] hours
);

    // Divider counter: counts 0 .. CLK_FREQ-1
    reg [31:0] div_count;

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            // Asynchronous reset: clear everything to 00:00:00
            div_count <= 32'd0;
            seconds   <= 6'd0;
            minutes   <= 6'd0;
            hours     <= 5'd0;
        end else begin
            if (div_count == CLK_FREQ - 1) begin
                // Terminal count reached: one watch-second has elapsed
                div_count <= 32'd0;

                if (seconds == 6'd59) begin
                    seconds <= 6'd0;

                    if (minutes == 6'd59) begin
                        minutes <= 6'd0;

                        if (hours == 5'd23)
                            hours <= 5'd0;
                        else
                            hours <= hours + 1'b1;
                    end else begin
                        minutes <= minutes + 1'b1;
                    end
                end else begin
                    seconds <= seconds + 1'b1;
                end
            end else begin
                div_count <= div_count + 1'b1;
            end
        end
    end

endmodule
