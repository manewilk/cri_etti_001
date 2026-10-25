#!/bin/bash
source "$(dirname "$0")/../lib/test_lib.sh"
incepe_test "11 - proiect fpv"
cd "$DIR_CANDIDAT" || exit 1
DATE="$DIR_LECTIE/date"
cere_script analiza_zbor.sh

# extrage valoarea unei metrici din blocul text
val() { printf '%s\n' "$1" | sed -n "s/^$2: *//p"; }
# |a-b| <= tol ?
aprox() { awk -v a="$1" -v b="$2" -v t="$3" 'BEGIN { d = a - b; if (d < 0) d = -d; exit !(d <= t) }'; }
verifica_aprox() { if [[ -n $3 ]] && aprox "$2" "$3" "$4"; then _ok "$1 ($3 ~ $2)"; else _fail "$1" "asteptat ~$2 (toleranta $4)" "obtinut: $3"; fi; }

verifica_contine "foloseste set -euo pipefail" "set -euo pipefail" "$(cat ./analiza_zbor.sh)"
verifica_contine "foloseste getopts" "getopts" "$(cat ./analiza_zbor.sh)"
verifica_contine "are functia analizeaza" "analizeaza" "$(cat ./analiza_zbor.sh)"

lin="$(bash ./analiza_zbor.sh "$DATE/zbor_lin.csv")"
pomp="$(bash ./analiza_zbor.sh "$DATE/zbor_pompat.csv")"
verifica_egal "antet bloc" "== zbor_lin.csv" "$(printf '%s\n' "$lin" | sed -n 1p)"
verifica_aprox "durata zbor_lin" 19.95 "$(val "$lin" durata_s)" 0.06
verifica_aprox "throttle_mediu zbor_lin" 0.57 "$(val "$lin" throttle_mediu)" 0.03
verifica_aprox "throttle_max zbor_lin" 0.80 "$(val "$lin" throttle_max)" 0.01
verifica_aprox "pompaj zbor_lin (mic)" 0.35 "$(val "$lin" pompaj_inversari_pe_s)" 0.3
verifica_aprox "gyro_roll_max zbor_lin" 480.0 "$(val "$lin" gyro_roll_max)" 1.0
p_lin="$(val "$lin" pompaj_inversari_pe_s)"; p_pomp="$(val "$pomp" pompaj_inversari_pe_s)"
h_lin="$(val "$lin" hunting_roll)"; h_pomp="$(val "$pomp" hunting_roll)"
awk -v a="$p_pomp" -v b="$p_lin" 'BEGIN { exit !(a > 3 && a > 5 * b) }'; verifica_cod_iesire "pompajul e detectat (pompat >3/s si >5x lin: $p_pomp vs $p_lin)" 0 $?
awk -v a="$h_pomp" -v b="$h_lin" 'BEGIN { exit !(a > 1.5 * b) }'; verifica_cod_iesire "hunting-ul e detectat (pompat >1.5x lin: $h_pomp vs $h_lin)" 0 $?

j="$(bash ./analiza_zbor.sh -j "$DATE/zbor_lin.csv")"
verifica_egal "-j: o singura linie" 1 "$(printf '%s\n' "$j" | wc -l | tr -d ' ')"
verifica_contine "-j: contine fisier" '"fisier":"zbor_lin.csv"' "$j"
if command -v python3 >/dev/null; then
    printf '%s' "$j" | python3 -c 'import json,sys; d=json.load(sys.stdin); assert abs(d["durata_s"]-19.95)<0.06' 2>/dev/null
    verifica_cod_iesire "-j: JSON valid cu durata_s" 0 $?
fi
verifica_egal "doua fisiere: 2 blocuri" 2 "$(bash ./analiza_zbor.sh "$DATE/zbor_lin.csv" "$DATE/zbor_pompat.csv" | grep -c '^==')"
err="$(bash ./analiza_zbor.sh /nu/exista.csv 2>&1 >/dev/null)"; cod=$?
verifica_contine "fisier lipsa: mesaj stderr" "nu exista" "$err"
verifica_cod_iesire "fisier lipsa: cod 2" 2 $cod
sfarsit_test
