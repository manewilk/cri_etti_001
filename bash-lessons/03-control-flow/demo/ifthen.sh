#!/bin/bash
cale=${1:-/etc/hosts}
if [[ -e $cale ]]; then
    echo "$cale exista"
    if [[ -d $cale ]]; then
        echo "  ... si e folder"
    elif [[ -w $cale ]]; then
        echo "  ... si pot scrie in el"
    else
        echo "  ... dar NU pot scrie in el (incearca cu sudo)"
    fi
else
    echo "$cale nu exista"
fi
# if-ul testeaza o comanda oarecare: grep -q nu afiseaza, doar returneaza 0/1
if grep -q "localhost" /etc/hosts; then
    echo "localhost e definit in /etc/hosts"
fi
echo "codul de iesire al ultimului grep: $?"
