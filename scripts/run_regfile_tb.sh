#!/usr/bin/env zsh

set -e
cd "$(dirname "$0")/.."

vcom -2008 rtl/regfile.vhd
vlog -sv tb/regfile_tb.sv
vsim -c regfile_tb -do "run -all;quit -f"
