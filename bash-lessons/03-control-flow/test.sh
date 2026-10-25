#!/bin/bash
source "$(dirname "$0")/../lib/test_lib.sh"
incepe_test "03 - control flow"
cd "$DIR_CANDIDAT" || exit 1

cere_script clasifica.sh
verifica_egal "clasifica -5" negativ "$(bash ./clasifica.sh -5)"
verifica_egal "clasifica 0"  zero    "$(bash ./clasifica.sh 0)"
verifica_egal "clasifica 7"  mic     "$(bash ./clasifica.sh 7)"
verifica_egal "clasifica 10" mare    "$(bash ./clasifica.sh 10)"

cere_script meniu.sh
verifica_egal "meniu: poate, da" $'Raspunde da sau nu\nOK' "$(printf 'poate\nda\n' | bash ./meniu.sh)"
verifica_egal "meniu: n" "Anulat" "$(printf 'n\n' | bash ./meniu.sh)"
verifica_egal "meniu: y se opreste imediat" "OK" "$(printf 'y\nnu\n' | bash ./meniu.sh)"

cere_script tabla.sh
out="$(bash ./tabla.sh 7)"
verifica_egal "tabla 7 are 10 linii" 10 "$(printf '%s\n' "$out" | wc -l | tr -d ' ')"
verifica_egal "tabla 7 linia 1"  "7 x 1 = 7"   "$(printf '%s\n' "$out" | sed -n 1p)"
verifica_egal "tabla 7 linia 10" "7 x 10 = 70" "$(printf '%s\n' "$out" | sed -n 10p)"

cere_script numara.sh
tmp=$(mktemp); printf '#!/bin/bash\n# comentariu\necho x\n  # nu e la inceput\n#ultimul\n' > "$tmp"
verifica_egal "numara comentariile" 3 "$(bash ./numara.sh "$tmp")"
rm -f "$tmp"
sfarsit_test
