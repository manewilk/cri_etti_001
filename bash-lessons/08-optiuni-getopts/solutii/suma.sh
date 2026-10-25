#!/bin/bash
m=1
while getopts ":m:" opt; do
    case $opt in
        m) m=$OPTARG ;;
        *) echo "optiune gresita" >&2; exit 2 ;;
    esac
done
shift $((OPTIND - 1))
s=0
for n in "$@"; do ((s += n)); done
echo $((s * m))
