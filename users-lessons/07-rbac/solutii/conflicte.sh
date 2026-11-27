#!/bin/bash
utilizatori=${1:?utilizatori.csv}; roluri=${2:?roluri.csv}; a=${3:?permisiune A}; b=${4:?permisiune B}
awk -F, -v a="$a" -v b="$b" '
    FNR == 1 { next }
    NR == FNR { if ($2 == a) ra[$1] = 1; if ($2 == b) rb[$1] = 1; next }   # roluri.csv: ce roluri dau a / b
    $2 in ra { are_a[$1] = 1 }
    $2 in rb { are_b[$1] = 1 }
    END { for (u in are_a) if (u in are_b) print u }
' "$roluri" "$utilizatori" | sort
