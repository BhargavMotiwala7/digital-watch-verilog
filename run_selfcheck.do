# ------------------------------------------------------------------------------
# run_selfcheck.do - compile and simulate the self-checking testbench in Questa
#
# In the Questa Transcript window:
#     cd {C:/path/to/digital_watch}
#     do run_selfcheck.do
#
# Expected last lines in the Transcript:
#     Total errors             : 0
#     RESULT: ALL TESTS PASSED
# ------------------------------------------------------------------------------
transcript on
quit -sim

if {[file exists work]} {
    vdel -lib work -all
}

vlib work
vmap work work

vlog digital_watch.v
vlog digital_watch_selfcheck_tb.v

vsim -voptargs=+acc -onfinish stop work.digital_watch_selfcheck_tb

view wave

add wave sim:/digital_watch_selfcheck_tb/clk
add wave sim:/digital_watch_selfcheck_tb/rst
add wave -radix unsigned sim:/digital_watch_selfcheck_tb/hours
add wave -radix unsigned sim:/digital_watch_selfcheck_tb/minutes
add wave -radix unsigned sim:/digital_watch_selfcheck_tb/seconds
add wave -radix unsigned sim:/digital_watch_selfcheck_tb/dut/div_count
add wave -radix unsigned sim:/digital_watch_selfcheck_tb/errors

configure wave -namecolwidth 220
configure wave -valuecolwidth 100

run -all

wave zoom full
