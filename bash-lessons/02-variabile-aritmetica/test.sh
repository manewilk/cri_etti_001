#!/bin/bash
source "$(dirname "$0")/../lib/test_lib.sh"
incepe_test "02 - variabile si aritmetica"
cd "$DIR_CANDIDAT" || exit 1

cere_script calc.sh
verifica_egal "7 + 6"  13 "$(bash ./calc.sh 7 + 6)"
verifica_egal "7 - 10" -3 "$(bash ./calc.sh 7 - 10)"
verifica_egal "7 x 6"  42 "$(bash ./calc.sh 7 x 6)"
verifica_egal "7 / 2 (intreg)" 3 "$(bash ./calc.sh 7 / 2)"
verifica_egal "7 % 2"  1  "$(bash ./calc.sh 7 % 2)"
verifica_egal "operator necunoscut: mesaj" "operator necunoscut: ?" "$(bash ./calc.sh 1 '?' 2)"
bash ./calc.sh 1 '?' 2 >/dev/null; verifica_cod_iesire "operator necunoscut: exit 1" 1 $?

cere_script compara.sh
verifica_egal "01 vs 1"  $'text: diferit\nnumeric: egal'    "$(bash ./compara.sh 01 1)"
verifica_egal "5 vs 5"   $'text: egal\nnumeric: egal'       "$(bash ./compara.sh 5 5)"
verifica_egal "10 vs 9"  $'text: diferit\nnumeric: diferit' "$(bash ./compara.sh 10 9)"
sfarsit_test
