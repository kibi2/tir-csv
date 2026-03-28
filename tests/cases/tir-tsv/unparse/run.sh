#!/bin/sh
set -eu
exec > out-actual.txt 2>&1

tir-csv unparse --delimiter "\t" < "$TIRENVI_ROOT/tests/data/complex.tir"
