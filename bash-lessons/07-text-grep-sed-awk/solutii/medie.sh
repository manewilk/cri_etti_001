#!/bin/bash
awk -F, -v c="$2" 'NR > 1 { s += $c; n++ } END { printf "%.2f\n", s / n }' "$1"
