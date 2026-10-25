#!/bin/bash
p=$1
f=${p##*/}
echo "dir: ${p%/*}"
echo "fisier: $f"
echo "baza: ${f%%.*}"
echo "ext: ${f#*.}"
