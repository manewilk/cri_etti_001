#!/bin/bash
source "$(dirname "$0")/../lib/test_lib.sh"
incepe_test "07 - text"
cd "$DIR_CANDIDAT" || exit 1
DATE="$DIR_LECTIE/date"

cere_script top_throttle.sh
verifica_egal "top_throttle zbor.csv" $'0.6,0.95,0.10,-0.20,0.00\n0.5,0.80,0.40,-0.10,0.10\n0.7,0.70,-0.20,-0.10,-0.05' "$(bash ./top_throttle.sh "$DATE/zbor.csv")"

cere_script medie.sh
verifica_egal "medie throttle (col 2)" 0.53 "$(bash ./medie.sh "$DATE/zbor.csv" 2)"
verifica_egal "medie yaw (col 5)" 0.01 "$(bash ./medie.sh "$DATE/zbor.csv" 5)"

cere_script curata.sh
out="$(bash ./curata.sh "$DATE/murdar.csv")"
verifica_egal "curata: 4 linii" 4 "$(printf '%s\n' "$out" | wc -l | tr -d ' ')"
verifica_egal "curata: antet" "t,throttle,roll" "$(printf '%s\n' "$out" | sed -n 1p)"
verifica_egal "curata: linia 3" "0.1,0.20,0.05" "$(printf '%s\n' "$out" | sed -n 3p)"

cere_script erori.sh
out="$(bash ./erori.sh "$DATE/jurnal.log")"
verifica_egal "erori: prima linie INFO 4" "INFO 4" "$(printf '%s\n' "$out" | sed -n 1p)"
verifica_contine "erori: WARN 2" "WARN 2" "$out"
verifica_contine "erori: ERROR 2" "ERROR 2" "$out"
verifica_egal "erori: 3 linii" 3 "$(printf '%s\n' "$out" | wc -l | tr -d ' ')"
sfarsit_test
