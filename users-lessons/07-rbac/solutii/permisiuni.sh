#!/bin/bash
u=${1:?user}; utilizatori=${2:?utilizatori.csv}; roluri=${3:?roluri.csv}
awk -F, -v u="$u" '
    FNR == 1 { next }                                  # antetul
    NR == FNR { if ($1 == u) rol[$2] = 1; next }       # primul fisier: rolurile lui u
    $1 in rol { print $2 }                             # al doilea: permisiunile acelor roluri
' "$utilizatori" "$roluri" | sort -u
