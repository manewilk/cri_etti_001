#!/bin/bash
# Versiunea reparata a lui demo/buggy.sh
nume=$1
if [[ -n $nume ]]
then                        # 1. "tehn" -> "then" (sintaxa)
    touch "$nume"           # 2. ghilimele: numele cu spatii ramane un singur argument
    echo "creat: $nume"
fi
total=0
for f in *.txt; do
    [[ -e $f ]] || continue
    ((total++))             # 3. "$total+1" era concatenare de text, nu adunare
done
echo "total: $total"
