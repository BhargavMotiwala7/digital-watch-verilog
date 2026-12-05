# 24-Hour Digital Watch in Verilog HDL

Counting engine of a 24-hour digital watch, written in Verilog and verified by RTL simulation in Questa Altera Starter FPGA Edition.

Final capstone project for the VLSI internship at Zeravia.
Author: Bhargav Motiwala

## How it works

An FPGA board clock runs at 100 MHz, which is 100,000,000 cycles per second. A watch needs one update per second.

1. **Clock divider.** A 32-bit counter (`div_count`) counts clock cycles from 0 to `CLK_FREQ - 1`. When it reaches the terminal count it returns to 0 and the time advances by one second. The divider acts as a clock enable; no separate 1 Hz clock is generated.
2. **Seconds counter.** MOD-60, 6 bits, counts 0 to 59.
3. **Minutes counter.** MOD-60, 6 bits, increments when seconds rolls over from 59 to 0.
4. **Hours counter.** MOD-24, 5 bits, increments when minutes and seconds roll over together.
5. **Reset.** `rst` is asynchronous and active high. It clears the watch to 00:00:00.

After 23:59:59 the watch returns to 00:00:00.

## Ports

| Name       | Direction | Width | Description                                         |
|------------|-----------|-------|-----------------------------------------------------|
| `CLK_FREQ` | parameter | -     | Clock cycles per watch-second (default 100,000,000) |
| `clk`      | input     | 1     | Board clock, 100 MHz                                |
| `rst`      | input     | 1     | Asynchronous reset, active high                     |
| `seconds`  | output    | 6     | 0 to 59                                             |
| `minutes`  | output    | 6     | 0 to 59                                             |
| `hours`    | output    | 5     | 0 to 23                                             |

## Files

| File                           | Contents                                                     |
|--------------------------------|--------------------------------------------------------------|
| `digital_watch.v`              | RTL design                                                   |
| `digital_watch_tb.v`           | Demonstration testbench: full 24-hour run with printed time  |
| `digital_watch_selfcheck_tb.v` | Self-checking testbench with a reference model               |
| `run.do`                       | Questa script for the demonstration testbench                |
| `run_selfcheck.do`             | Questa script for the self-checking testbench                |

## Running the simulation

### Questa

Open Questa, then in the Transcript window:

```tcl
cd {C:/path/to/digital_watch}
do run.do
do run_selfcheck.do
```

### Icarus Verilog (alternative)

```sh
iverilog -o watch_tb digital_watch.v digital_watch_tb.v
vvp watch_tb

iverilog -o watch_selfcheck digital_watch.v digital_watch_selfcheck_tb.v
vvp watch_selfcheck
```

## Why the testbench uses CLK_FREQ = 10

Simulating a full day at the hardware setting would need 8.64 x 10^12 clock cycles. The testbenches override `CLK_FREQ` to 10, so the same counting logic runs through 24 hours in 864,000 cycles.

| Item                         | Hardware    | Testbench    |
|------------------------------|-------------|--------------|
| Clock period                 | 10 ns       | 10 ns        |
| `CLK_FREQ`                   | 100,000,000 | 10           |
| Duration of one watch-second | 1 s         | 100 ns       |
| Duration of 24 hours         | 24 h        | 8,640,000 ns |

## Results

**Demonstration testbench.** The watch counts from 00:00:00 through 23:59:59 and returns to 00:00:00. The simulation finishes at 8,640,020 ns (20 ns of reset plus 8,640,000 ns of run time).

**Self-checking testbench.** The watch outputs are compared with a reference model on every clock cycle. Output from Questa:

```
==============================================
 DIGITAL WATCH - SELF-CHECKING TESTBENCH
==============================================
Test 1: reset holds 00:00:00           PASS
Test 2: 24-hour run, checked every clock cycle
  Rollover 00:00:59 -> 00:01:00      PASS
  Rollover 00:59:59 -> 01:00:00      PASS
  Rollover 12:59:59 -> 13:00:00      PASS
  Rollover 23:59:59 -> 00:00:00      PASS
Test 3: asynchronous reset mid-run     PASS
Test 4: restart after reset (00:02:05)   PASS
----------------------------------------------
Rollover points verified : 4 of 4
Total checks performed   : 866004
Total errors             : 0
RESULT: ALL TESTS PASSED
==============================================
```

## Possible extensions

- BCD conversion and seven-segment display driver
- Push buttons to set the time, with debouncing
- 12-hour / 24-hour display selection
- Alarm, stopwatch and countdown timer modes

## Tools

- Verilog HDL
- Questa Altera Starter FPGA Edition 2025.2
