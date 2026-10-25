#!/bin/bash
n=$1
if (( n < 0 )); then echo negativ
elif (( n == 0 )); then echo zero
elif (( n < 10 )); then echo mic
else echo mare
fi
