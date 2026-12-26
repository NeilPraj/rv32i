#!/usr/bin/env zsh

set -e
cd "$(dirname "$0")/.."

vcom -2008 rtl/rv32i_pkg.vhd rtl/decoder.vhd
