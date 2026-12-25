#!/usr/bin/env zsh

set -e
cd "$(dirname "$0")/.."

vcom -2008 rtl/rv32i_pkg.vhd rtl/immgen.vhd
print
vlog -sv tb/immgen_tb.sv
print
vsim -c immgen_tb -do "run -all; quit -f"
