#!/bin/bash
grep 'Failed password' "${1:?auth.log}" \
    | grep -oE 'from [0-9]+\.[0-9]+\.[0-9]+\.[0-9]+' \
    | awk '{print $2}' | sort | uniq -c \
    | sort -k1,1nr -k2,2 \
    | awk '{print $1, $2}'
