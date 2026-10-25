#!/bin/bash
valid=0
while (( valid == 0 )); do
    echo -n "Armezi drona? (da/nu) "
    read -r raspuns || exit 1        # exit daca stdin s-a terminat
    case "$raspuns" in
        da|DA|d|y|Y) echo "ARMAT. Atentie la elice!"; valid=1 ;;
        [nN]*)       echo "Dezarmat."; valid=1 ;;
        *)           echo "Raspunde da sau nu." ;;
    esac
done
