#!/bin/bash
n=0
while read -r linie; do
    [[ -n $linie ]] && ((n++))
done
echo "$n"
