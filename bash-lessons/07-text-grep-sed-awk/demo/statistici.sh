#!/bin/bash
# Statistici rapide pentru un CSV cu antet: nume coloana, min, max, medie
f=${1:?dau un fisier CSV}
antet=$(head -1 "$f")
IFS=, read -r -a nume <<< "$antet"
for ((c = 1; c <= ${#nume[@]}; c++)); do
    awk -F, -v c="$c" -v nume="${nume[c-1]}" '
        NR == 1 { next }
        NR == 2 { min = max = $c }
        { s += $c; if ($c < min) min = $c; if ($c > max) max = $c; n++ }
        END { printf "%-10s min=%7.2f max=%7.2f medie=%7.2f (n=%d)\n", nume, min, max, s/n, n }
    ' "$f"
done
