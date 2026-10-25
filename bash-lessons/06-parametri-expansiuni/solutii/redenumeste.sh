#!/bin/bash
veche=$1; noua=$2; shift 2
for f in "$@"; do
    if [[ $f == *.$veche ]]; then
        echo "$f -> ${f%.$veche}.$noua"
    fi
done
