# ------------------------------------------------------------------------------
# run.do - compile and simulate the 24-hour demonstration testbench in Questa
#
# In the Questa Transcript window:
#     cd {C:/path/to/digital_watch}
#     do run.do
# ------------------------------------------------------------------------------
transcript on
quit -sim

if {[file exists work]} {
    vdel -lib work -all
}

vlib work
vmap work work

vlog digital_watch.v
vlog digital_watch_tb.v

# -onfinish stop keeps the Questa window open when the testbench calls $finish
vsim -voptargs=+acc -onfinish stop work.digital_watch_tb

view wave

add wave sim:/digital_watch_tb/clk
add wave sim:/digital_watch_tb/rst
add wave -radix unsigned sim:/digital_watch_tb/hours
add wave -radix unsigned sim:/digital_watch_tb/minutes
add wave -radix unsigned sim:/digital_watch_tb/seconds
add wave -radix unsigned sim:/digital_watch_tb/dut/div_count

configure wave -namecolwidth 180
configure wave -valuecolwidth 100

run -all

wave zoom full
