#!/bin/bash
while read -r r; do
    case "$r" in
        da|DA|d|y) echo OK; exit 0 ;;
        nu|NU|n)   echo Anulat; exit 0 ;;
        *)         echo "Raspunde da sau nu" ;;
    esac
done
