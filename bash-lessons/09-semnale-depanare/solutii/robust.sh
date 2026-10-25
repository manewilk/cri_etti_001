#!/bin/bash
set -euo pipefail
if (( $# < 1 )); then
    echo "folosire: $0 FISIER" >&2
    exit 2
fi
fisier=$1
if [[ ! -f $fisier ]]; then
    echo "eroare: $fisier nu exista" >&2
    exit 2
fi
echo "linii: $(wc -l < "$fisier" | tr -d ' ')"
