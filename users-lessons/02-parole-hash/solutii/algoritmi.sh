#!/bin/bash
sort -t: -k1,1 "${1:?dau fisierul shadow}" | while IFS=: read -r nume hash _; do
    case "$hash" in
        "")       alg=fara-parola ;;
        '!'*|'*'*) alg=blocat ;;
        '$1$'*)   alg=md5 ;;
        '$5$'*)   alg=sha256 ;;
        '$6$'*)   alg=sha512 ;;
        '$2'*)    alg=bcrypt ;;
        '$y$'*)   alg=yescrypt ;;
        *)        alg=necunoscut ;;
    esac
    echo "$nume: $alg"
done
