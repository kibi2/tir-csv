#!/bin/sh
# help
set -u

tir-csv help > gen.txt 2>&1
grep -vE '^tir-csv [0-9]' gen.txt > out-actual.txt || true