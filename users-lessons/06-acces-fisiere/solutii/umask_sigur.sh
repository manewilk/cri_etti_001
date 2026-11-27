#!/bin/bash
d=${1:?folder}
umask 027                 # 666-027 = 640 pentru fisiere, 777-027 = 750 pentru foldere
echo "secret" > "$d/privat.txt"
mkdir -p "$d/d"
