#!/bin/bash
echo "--- lista explicita"
for motor in fata-stanga fata-dreapta spate-stanga spate-dreapta; do
    echo "verific motorul $motor"
done
echo "--- interval {1..3} si litere {A..C}"
for i in {1..3}; do echo -n "$i "; done; echo
for l in {A..C}; do echo -n "$l "; done; echo
echo "--- seq cu pas: 0 25 50 75 100 (procent gaz)"
for gaz in $(seq 0 25 100); do echo -n "$gaz% "; done; echo
echo "--- stil C"
for ((i = 0; i < 3; i++)); do echo "iteratia $i"; done
echo "--- peste fisiere (glob)"
for f in *.sh; do echo "script: $f"; done
echo "--- peste cuvintele dintr-un fisier"
for cuvant in $(<date.txt); do echo -n "[$cuvant] "; done; echo
