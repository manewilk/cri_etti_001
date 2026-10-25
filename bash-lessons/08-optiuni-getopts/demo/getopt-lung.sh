#!/bin/bash
# getopt (GNU, util-linux) stie si optiuni lungi. Nu e disponibil peste tot.
OPTS=$(getopt -o vo:n -l verbose,output:,dry-run,help -n "$0" -- "$@") || exit 2
eval set -- "$OPTS"            # re-aseaza argumentele normalizate in $1 $2 ...
verbose=0; iesire=""; simulare=0
while true; do
    case "$1" in
        -v|--verbose) verbose=1; shift ;;
        -o|--output)  iesire=$2; shift 2 ;;
        -n|--dry-run) simulare=1; shift ;;
        --help)       echo "Folosire: $0 [-v|--verbose] [-o|--output F] [-n|--dry-run] ARG..."; exit 0 ;;
        --)           shift; break ;;
    esac
done
echo "verbose=$verbose iesire=[$iesire] simulare=$simulare restul: $*"
