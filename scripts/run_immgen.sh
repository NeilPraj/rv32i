#!/usr/bin/env zsh

set -e
cd "$(dirname "$0")/.."

vcom -2008 rtl/immgen.vhd
print
vlog -sv tb/immgen_tb.sv
vsim -c immgen_tb -do "run -all; quit -f"
