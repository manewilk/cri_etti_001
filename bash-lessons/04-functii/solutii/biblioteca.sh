#!/bin/bash
# Solutie lectia 04. Se foloseste cu: source biblioteca.sh
maxim() {
    if (( $1 > $2 )); then echo "$1"; else echo "$2"; fi
}
este_numar() {
    [[ $1 =~ ^-?[0-9]+$ ]]
}
repeta() {
    local n=$1 text=$2 i
    for ((i = 0; i < n; i++)); do echo "$text"; done
}
medie() {
    local suma=0 x
    for x in "$@"; do ((suma += x)); done
    echo $((suma / $#))
}
