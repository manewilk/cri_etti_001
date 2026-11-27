#!/bin/bash
if (( EUID != 0 )); then
    echo "trebuie rulat ca root" >&2
    exit 1
fi
echo "ok root"
