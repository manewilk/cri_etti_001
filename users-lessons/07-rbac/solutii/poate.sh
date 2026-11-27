#!/bin/bash
u=${1:?user}; perm=${2:?permisiune}; utilizatori=${3:?utilizatori.csv}; roluri=${4:?roluri.csv}
if awk -F, -v u="$u" -v p="$perm" '
        FNR == 1 { next }
        NR == FNR { if ($1 == u) rol[$2] = 1; next }
        ($1 in rol) && $2 == p { gasit = 1 }
        END { exit !gasit }
    ' "$utilizatori" "$roluri"
then echo PERMIS
else echo REFUZAT; exit 1      # refuz implicit: tot ce nu e gasit explicit
fi
