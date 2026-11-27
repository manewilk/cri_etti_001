#!/bin/bash
grep -Ev '^[[:space:]]*(#|$)' "${1:?fisier}" \
    | awk '/NOPASSWD:[[:space:]]*ALL[[:space:]]*$/ {print $1}' \
    | LC_ALL=C sort
