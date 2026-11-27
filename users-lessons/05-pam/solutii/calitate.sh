#!/bin/bash
f=${1:?fisier}
seteaza() {   # cheie valoare
    local cheie=$1 valoare=$2
    if grep -Eq "^[#[:space:]]*${cheie}[[:space:]]*=" "$f"; then
        # 0,/regex/ = doar pana la prima potrivire (GNU sed)
        sed -i -E "0,/^[#[:space:]]*${cheie}[[:space:]]*=.*/s//$cheie = $valoare/" "$f"
    else
        echo "$cheie = $valoare" >> "$f"
    fi
}
seteaza minlen 12
seteaza minclass 3
