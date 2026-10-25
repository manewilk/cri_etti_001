#!/bin/bash
source "$(dirname "$0")/../lib/test_lib.sh"
incepe_test "09 - semnale si depanare"
cd "$DIR_CANDIDAT" || exit 1

cere_script curat.sh
cale="$(bash ./curat.sh | head -1)"
verifica_regex "curat.sh afiseaza o cale temporara" '^/' "$cale"
verifica_fisier_lipseste "fisierul temporar a fost sters la iesire" "$cale"
verifica_contine "curat.sh foloseste trap EXIT" "EXIT" "$(cat ./curat.sh)"

cere_script robust.sh
verifica_contine "robust.sh are set -euo pipefail" "set -euo pipefail" "$(cat ./robust.sh)"
tmp=$(mktemp); printf 'a\nb\nc\n' > "$tmp"
verifica_egal "robust.sh pe fisier cu 3 linii" "linii: 3" "$(bash ./robust.sh "$tmp")"
rm -f "$tmp"
err="$(bash ./robust.sh /nu/exista 2>&1 >/dev/null)"; cod=$?
verifica_contine "robust.sh fisier lipsa: mesaj" "nu exista" "$err"
verifica_cod_iesire "robust.sh fisier lipsa: cod 2" 2 $cod
bash ./robust.sh >/dev/null 2>&1; verifica_cod_iesire "robust.sh fara argument: cod 2" 2 $?

cere_script buggy_fixed.sh
sandbox=$(mktemp -d)
out="$(cd "$sandbox" && bash "$DIR_CANDIDAT/buggy_fixed.sh" "fisier cu spatii.txt")"
verifica_egal "buggy_fixed creeaza fisierul cu spatii" "creat: fisier cu spatii.txt" "$(printf '%s\n' "$out" | sed -n 1p)"
verifica_fisier_exista "fisierul cu spatii exista (un singur fisier)" "$sandbox/fisier cu spatii.txt"
verifica_egal "buggy_fixed numara corect" "total: 1" "$(printf '%s\n' "$out" | sed -n 2p)"
rm -rf "$sandbox"
if command -v shellcheck >/dev/null; then
    sc="$(shellcheck -S warning ./buggy_fixed.sh 2>&1)"
    verifica_egal "shellcheck nu raporteaza nimic" "" "$sc"
fi

cere_script fundal.sh
out="$(bash ./fundal.sh 2>&1)"
pid="$(printf '%s\n' "$out" | sed -n 's/^pornit: \([0-9]*\)$/\1/p')"
verifica_regex "fundal.sh afiseaza PID" '^[0-9]+$' "$pid"
verifica_egal "fundal.sh ultima linie oprit" "oprit" "$(printf '%s\n' "$out" | tail -1)"
if [[ -n $pid ]]; then
    kill -0 "$pid" 2>/dev/null; verifica_cod_iesire "procesul $pid nu mai exista" 1 $?
fi
sfarsit_test
