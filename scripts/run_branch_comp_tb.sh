#!/usr/bin/env zsh

set -e
cd "$(dirname "$0")/.."

clear
vcom -2008 rtl/rv32i_pkg.vhd rtl/branch_comp.vhd
print
vlog -sv tb/rv32i_tb_pkg.sv tb/branch_comp_tb.sv
print
vsim -c branch_comp_tb -do "run -all;quit -f"
