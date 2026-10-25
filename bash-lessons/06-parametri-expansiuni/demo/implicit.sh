#!/bin/bash
echo "FISIER=[${FISIER}]"
echo "\${FISIER:-/tmp/implicit} -> ${FISIER:-/tmp/implicit}   (FISIER ramane [${FISIER}])"
echo "\${FISIER:=/tmp/implicit} -> ${FISIER:=/tmp/implicit}   (acum FISIER=[${FISIER}])"
echo "\${FISIER:+setat}        -> ${FISIER:+setat}"
unset GOL
echo "urmeaza \${GOL:?mesaj}: scriptul se opreste aici cu eroare pe stderr"
: "${GOL:?variabila GOL lipseste}"
echo "nu se ajunge aici"
