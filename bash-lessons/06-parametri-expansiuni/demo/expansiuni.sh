#!/bin/bash
p=${1:-/usr/local/bin/zbor.tar.gz}
echo "p                = $p"
echo "lungime \${#p}    = ${#p}"
echo "\${p##*/}  (basename)      = ${p##*/}"
echo "\${p%/*}   (dirname)       = ${p%/*}"
echo "\${p%.*}   (fara ultima ext) = ${p%.*}"
echo "\${p%%.*}  (fara toate ext)  = ${p%%.*}"
f=${p##*/}
echo "\${f#*.}   (toate extensiile) = ${f#*.}"
echo "\${p:5:5}  (subsir)        = ${p:5:5}"
echo "\${p//\//_} (inlocuire)    = ${p//\//_}"
echo "\${f^^}    (majuscule)     = ${f^^}"
x=HOME
echo "indirect: x=$x, \${!x} = ${!x}"
