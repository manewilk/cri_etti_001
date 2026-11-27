#!/bin/bash
shadow=${1:?shadow}; user=${2:?user}; lista=${3:?lista de cuvinte}
hash=$(awk -F: -v u="$user" '$1 == u {print $2}' "$shadow")
if [[ $hash != '$1$'* ]]; then echo "hash-ul lui $user nu e MD5" >&2; exit 2; fi
IFS='$' read -r _ _ sare _ <<< "$hash"        # $1$SARE$HASH -> campul 3
while IFS= read -r cuvant; do
    if [[ $(openssl passwd -1 -salt "$sare" "$cuvant") == "$hash" ]]; then
        echo "parola: $cuvant"; exit 0
    fi
done < "$lista"
echo negasit; exit 1
