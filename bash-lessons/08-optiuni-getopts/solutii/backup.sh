#!/bin/bash
verbose=0; simulare=0; sursa=""; dest=""
while getopts ":nvs:d:" opt; do
    case $opt in
        n)  simulare=1 ;;
        v)  verbose=1 ;;
        s)  sursa=$OPTARG ;;
        d)  dest=$OPTARG ;;
        :)  echo "optiunea -$OPTARG cere un argument" >&2; exit 2 ;;
        \?) echo "optiune necunoscuta: -$OPTARG" >&2; exit 2 ;;
    esac
done
shift $((OPTIND - 1))
if [[ -z $sursa || -z $dest ]]; then
    echo "eroare: -s SURSA si -d DEST sunt obligatoriu de dat" >&2
    exit 2
fi
(( verbose )) && echo "verbose: activ"
echo "backup: $sursa -> $dest"
(( simulare )) && echo "mod: simulare"
exit 0
