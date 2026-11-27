#!/bin/bash
source "$(dirname "$0")/../lib/test_lib.sh"
incepe_test "07 - RBAC"
cd "$DIR_CANDIDAT" || exit 1
U="$DIR_LECTIE/date/utilizatori.csv"; R="$DIR_LECTIE/date/roluri.csv"; C="$DIR_LECTIE/date/comenzi.csv"

cere_script permisiuni.sh
verifica_egal "permisiunile anei (un rol)" $'loguri:citeste\nzbor:inregistreaza' "$(bash ./permisiuni.sh ana "$U" "$R" 2>/dev/null)"
verifica_egal "permisiunile marei (doua roluri, fara duplicate)" $'elevi:noteaza\nloguri:citeste\nzbor:inregistreaza' "$(bash ./permisiuni.sh mara "$U" "$R" 2>/dev/null)"
verifica_egal "utilizator necunoscut: nimic" "" "$(bash ./permisiuni.sh nimeni "$U" "$R" 2>/dev/null)"

cere_script poate.sh
out="$(bash ./poate.sh dan firmware:scrie "$U" "$R" 2>/dev/null)"; cod=$?
verifica_egal "dan poate scrie firmware" "PERMIS" "$out"; verifica_cod_iesire "PERMIS: cod 0" 0 $cod
out="$(bash ./poate.sh dan firmware:aproba "$U" "$R" 2>/dev/null)"; cod=$?
verifica_egal "dan nu poate aproba firmware" "REFUZAT" "$out"; verifica_cod_iesire "REFUZAT: cod 1" 1 $cod
out="$(bash ./poate.sh nimeni loguri:citeste "$U" "$R" 2>/dev/null)"; cod=$?
verifica_egal "necunoscut: refuz implicit" "REFUZAT" "$out"; verifica_cod_iesire "necunoscut: cod 1" 1 $cod
verifica_egal "ana nu poate sterge loguri" "REFUZAT" "$(bash ./poate.sh ana loguri:sterge "$U" "$R" 2>/dev/null)"

cere_script conflicte.sh
verifica_egal "conflict scrie+aproba firmware" "ion" "$(bash ./conflicte.sh "$U" "$R" firmware:scrie firmware:aproba 2>/dev/null)"
verifica_egal "citeste loguri + inregistreaza zbor" $'ana\nmara' "$(bash ./conflicte.sh "$U" "$R" loguri:citeste zbor:inregistreaza 2>/dev/null)"
verifica_egal "niciun conflict: nimic" "" "$(bash ./conflicte.sh "$U" "$R" loguri:sterge firmware:scrie 2>/dev/null)"

cere_script genereaza_sudoers.sh
asteptat='%admin ALL=(root) NOPASSWD: /usr/sbin/useradd, /usr/sbin/usermod, /usr/sbin/userdel
%mecanic ALL=(root) NOPASSWD: /usr/bin/systemctl restart telemetrie, /usr/bin/journalctl -u telemetrie
%pilot ALL=(root) NOPASSWD: /usr/bin/du -sh /var/log/zboruri'
out="$(bash ./genereaza_sudoers.sh "$C" 2>/dev/null)"
verifica_egal "fragmentul sudoers generat" "$asteptat" "$out"
if command -v visudo >/dev/null; then
    tmp=$(mktemp); printf '%s\n' "$out" > "$tmp"
    visudo -cf "$tmp" >/dev/null 2>&1; verifica_cod_iesire "fragmentul trece de visudo -cf" 0 $?
    rm -f "$tmp"
fi
sfarsit_test
