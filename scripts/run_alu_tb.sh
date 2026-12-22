#!/usr/bin/env zsh

vcom -2008 ../rtl/rv32i_pkg.vhd ../rtl/alu.vhd 
vlog -sv ../tb/alu_tb.sv
vsim -c alu_tb -do "run -all;quit -f"

rm -r work/
