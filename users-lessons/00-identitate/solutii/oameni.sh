#!/bin/bash
awk -F: '$3 >= 1000 && $3 < 65534 && $7 !~ /(nologin|false)$/ {print $1}' "${1:?dau fisierul passwd}" | sort
