#!/bin/bash
source "$(dirname "$0")/../lib/test_lib.sh"
incepe_test "00 - orientare"
cd "$DIR_LECTIE" || exit 1
if [[ $DIR_CANDIDAT != "$DIR_LECTIE" ]]; then rm -rf sandbox; bash "$DIR_CANDIDAT/rezolvare.sh"; fi

verifica_folder_exista "sandbox/proiect/src exista"  sandbox/proiect/src
verifica_folder_exista "sandbox/proiect/docs exista" sandbox/proiect/docs
verifica_folder_exista "sandbox/proiect/test exista" sandbox/proiect/test
verifica_fisier_exista "comenzi.txt exista" sandbox/proiect/docs/comenzi.txt
[[ -f sandbox/proiect/docs/comenzi.txt ]] && verifica_egal "comenzi.txt are 5 linii" 5 "$(wc -l < sandbox/proiect/docs/comenzi.txt | tr -d ' ')"
verifica_fisier_exista "man_ls.txt exista" sandbox/man_ls.txt
[[ -f sandbox/man_ls.txt ]] && verifica_contine "man_ls.txt descrie ls" "list directory contents" "$(cat sandbox/man_ls.txt)"
verifica_fisier_exista "raspuns.txt exista" sandbox/raspuns.txt
[[ -f sandbox/raspuns.txt ]] && verifica_regex "raspuns.txt contine numele shell-ului" '^(bash|zsh|sh)$' "$(tr -d ' \n' < sandbox/raspuns.txt)"
sfarsit_test
