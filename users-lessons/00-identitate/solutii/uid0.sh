#!/bin/bash
awk -F: '$3 == 0 {print $1}' "${1:?dau fisierul passwd}" | sort
