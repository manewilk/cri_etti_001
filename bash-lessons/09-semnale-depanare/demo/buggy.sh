#!/bin/bash
# Creeaza fisierul primit ca argument si numara cate fisiere .txt sunt in folderul curent.
# Are 3 greseli. Gaseste-le cu: bash -n buggy.sh ; shellcheck buggy.sh ; bash -x buggy.sh x.txt
nume=$1
if [[ -n $nume ]]
tehn
    touch $nume
    echo "creat: $nume"
fi
total=0
for f in *.txt; do
    total=$total+1
done
echo "total: $total"
