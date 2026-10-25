#!/bin/bash
# Citeste stdin linie cu linie; primul cuvant in $a, al doilea in $b, restul in $rest
n=0
while read -r a b rest; do
    ((n++))
    echo "linia $n: a=[$a] b=[$b] rest=[$rest]"
done
echo "total linii: $n"
