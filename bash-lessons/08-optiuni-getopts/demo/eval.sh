#!/bin/bash
cd /etc || exit 1
c="ls -s | sort -n | tail -3"
echo "--- \$c direct: pipe-ul devine argument pentru ls (eroare):"
$c 2>&1 | head -3
echo "--- eval \"\$c\": sirul e interpretat ca o linie de comanda:"
eval "$c"
echo "--- alternativa sigura: array + functie, fara eval"
comanda=(ls -s)
"${comanda[@]}" | sort -n | tail -3
