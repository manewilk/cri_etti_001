#!/bin/bash
# Ruleaza test.sh din toate lectiile care au sarcini.
#   ./test_all.sh            -> verifica programele tale
#   ./test_all.sh --solutii  -> verifica solutiile de referinta (trebuie sa treaca toate)
cd "$(dirname "$0")" || exit 1
total=0; esuate=0
for t in [0-9][0-9]-*/test.sh; do
    total=$((total + 1))
    if bash "$t" "$@" > /tmp/test_out.$$ 2>&1; then
        echo "[ok]   $(dirname "$t")"
    else
        esuate=$((esuate + 1))
        echo "[FAIL] $(dirname "$t")"
        sed 's/^/       /' /tmp/test_out.$$ | grep -E 'FAIL|asteptat|obtinut|trebuia|creeaza|indiciu' | head -12
    fi
done
rm -f /tmp/test_out.$$
echo
echo "Lectii: $total, cu probleme: $esuate"
[[ $esuate -eq 0 ]]
