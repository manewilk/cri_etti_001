#!/bin/bash
source "$(dirname "$0")/../lib/test_lib.sh"
incepe_test "01 - primul script"
cd "$DIR_CANDIDAT" || exit 1

cere_script salut.sh
verifica_executabil "salut.sh e executabil" ./salut.sh
verifica_egal "salut.sh Cristi" "Salut, Cristi!" "$(bash ./salut.sh Cristi)"
verifica_egal "salut.sh fara argument" "Salut, pilot!" "$(bash ./salut.sh)"

cere_script info.sh
verifica_executabil "info.sh e executabil" ./info.sh
out="$(bash ./info.sh)"
verifica_egal "info.sh are 3 linii" 3 "$(printf '%s\n' "$out" | wc -l | tr -d ' ')"
verifica_egal "linia 1: user" "user: $USER" "$(printf '%s\n' "$out" | sed -n 1p)"
verifica_egal "linia 2: dir"  "dir: $PWD"   "$(printf '%s\n' "$out" | sed -n 2p)"
verifica_egal "linia 3: data" "data: $(date +%F)" "$(printf '%s\n' "$out" | sed -n 3p)"
sfarsit_test
