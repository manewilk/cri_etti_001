#!/bin/bash
set -euo pipefail
fisier=${1:?dau un fisier}
echo "citesc $fisier"
n=$(wc -l < "$fisier")      # daca fisierul lipseste, set -e opreste scriptul aici
echo "linii: $n"
