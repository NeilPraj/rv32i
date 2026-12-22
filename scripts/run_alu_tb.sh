#!/usr/bin/env zsh
#set -e

cd "$(dirname "$0")/.."

vcom -2008 rtl/rv32i_pkg.vhd /rtl/alu.vhd 
vlog -sv tb/alu_tb.sv
vsim -c alu_tb -do "run -all;quit -f"

