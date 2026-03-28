#!/bin/sh
# Test that newline and tab characters are correctly converted to \n and \t
# When a file name is specified, the absolute path of the file is output
set -eu
exec > out-actual.txt 2>&1

# tir-csv parse "$TIRENVI_ROOT/tests/data/complex.csv" | sed "s|$TIRENVI_ROOT|/<ABS_PATH>|g"

tir-csv parse "$TIRENVI_ROOT/tests/data/complex.csv"