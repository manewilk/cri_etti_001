#!/bin/bash
# Biblioteca demo: source biblioteca.sh
maxim() {
    if (( $1 > $2 )); then echo "$1"; else echo "$2"; fi
}
este_numar() {
    [[ $1 =~ ^-?[0-9]+$ ]]
}
