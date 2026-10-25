#!/bin/bash
verbose=0; iesire=""
folosire() { echo "Folosire: $0 [-v] [-o FISIER] [-h] FISIER_LOG..."; }
while getopts ":vo:h" opt; do
    case $opt in
        v)  verbose=1 ;;
        o)  iesire=$OPTARG ;;
        h)  folosire; exit 0 ;;
        :)  echo "eroare: optiunea -$OPTARG cere un argument" >&2; folosire >&2; exit 2 ;;
        \?) echo "eroare: optiune necunoscuta -$OPTARG" >&2; folosire >&2; exit 2 ;;
    esac
done
shift $((OPTIND - 1))
echo "verbose=$verbose iesire=[$iesire] argumente ramase ($#): $*"
