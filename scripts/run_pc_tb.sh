#!/usr/bin/env zsh

set -e
cd "$(dirname "$0")/.."

clear
vcom -2008 rtl/pc.vhd
print
vlog -sv tb/program_counter_tb.sv
print
vsim -c program_counter_tb -do "run -all;quit -f"
