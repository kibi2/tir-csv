#!/bin/sh
set -eu
exec > out-actual 2>&1

tir-csv unparse < "$TIRENVI_ROOT/tests/data/complex.tir"
