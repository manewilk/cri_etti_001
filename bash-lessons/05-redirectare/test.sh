#!/bin/bash
source "$(dirname "$0")/../lib/test_lib.sh"
incepe_test "05 - redirectare"
cd "$DIR_CANDIDAT" || exit 1
rm -rf iesire

cere_script separa.sh
bash ./separa.sh >/dev/null 2>&1
verifica_fisier_exista "iesire/ok.txt" iesire/ok.txt
verifica_fisier_exista "iesire/err.txt" iesire/err.txt
[[ -f iesire/ok.txt ]]  && verifica_egal "ok.txt contine doar /etc/hostname" "/etc/hostname" "$(cat iesire/ok.txt)"
[[ -f iesire/err.txt ]] && verifica_contine "err.txt contine eroarea" "nu_exista" "$(cat iesire/err.txt)"

cere_script raport.sh
verifica_egal "raport Cristi incepator" $'Pilot: Cristi\nNivel: incepator\nGenerat de: raport.sh' "$(bash ./raport.sh Cristi incepator)"

cere_script numara_linii.sh
verifica_egal "numara_linii: a,gol,b" 2 "$(printf 'a\n\nb\n' | bash ./numara_linii.sh)"
verifica_egal "numara_linii: gol" 0 "$(printf '' | bash ./numara_linii.sh)"
verifica_egal "numara_linii: 4 din 6" 4 "$(printf 'a\n\nb\nc\n\nd\n' | bash ./numara_linii.sh)"

cere_script log.sh
out1="$(bash ./log.sh prima intrare)"
bash ./log.sh "a doua" >/dev/null
verifica_regex "log.sh afiseaza data si mesajul" '^[0-9]{4}-[0-9]{2}-[0-9]{2} [0-9]{2}:[0-9]{2}:[0-9]{2} prima intrare$' "$out1"
verifica_egal "jurnal.log are 2 linii (append)" 2 "$(wc -l < iesire/jurnal.log | tr -d ' ')"
verifica_contine "jurnal.log contine a doua" "a doua" "$(tail -1 iesire/jurnal.log)"
rm -rf iesire
sfarsit_test
