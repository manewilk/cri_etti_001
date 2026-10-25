#!/bin/bash
n=0
while IFS= read -r linie; do
    if [[ $linie == \#* ]]; then ((n++)); fi
done < "$1"
echo "$n"
