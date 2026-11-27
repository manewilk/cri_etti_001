#!/bin/bash
u=${1:?user}; p=${2:?passwd}; g=${3:?group}
gid=$(awk -F: -v u="$u" '$1 == u {print $4}' "$p")
if [[ -z $gid ]]; then echo "utilizator necunoscut: $u" >&2; exit 1; fi
awk -F: -v u="$u" -v gid="$gid" '
    $3 == gid { print $1; next }                 # grupul primar
    { n = split($4, m, ","); for (i = 1; i <= n; i++) if (m[i] == u) print $1 }
' "$g" | sort -u
