#!/bin/bash
awk -F: '$2 == "" || $2 ~ /^\$1\$/ {print $1}' "${1:?dau fisierul shadow}" | sort
