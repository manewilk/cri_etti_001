#!/bin/bash
source "$(dirname "$0")/../lib/test_lib.sh"
incepe_test "00 - identitate"
cd "$DIR_CANDIDAT" || exit 1
D="$DIR_LECTIE/date"

cere_script oameni.sh
verifica_egal "oameni.sh: doar oamenii care se pot loga" $'ana\ndan\nmara' "$(bash ./oameni.sh "$D/passwd" 2>/dev/null)"

cere_script grupurile_lui.sh
verifica_egal "grupurile lui mara (primar + suplimentare)" $'adm\ninstructori\nmara\npiloti' "$(bash ./grupurile_lui.sh mara "$D/passwd" "$D/group" 2>/dev/null)"
verifica_egal "grupurile lui backup (doar primarul users)" "users" "$(bash ./grupurile_lui.sh backup "$D/passwd" "$D/group" 2>/dev/null)"
bash ./grupurile_lui.sh nimeni "$D/passwd" "$D/group" >/dev/null 2>&1
verifica_cod_iesire "utilizator necunoscut: cod 1" 1 $?

cere_script uid0.sh
verifica_egal "uid0.sh gaseste root si intrusul" $'root\ntoor' "$(bash ./uid0.sh "$D/passwd" 2>/dev/null)"

cere_script eu.sh
verifica_egal "eu.sh" "user=$(id -un) uid=$(id -u) gid=$(id -g) grupuri=$(id -G | wc -w | tr -d ' ')" "$(bash ./eu.sh 2>/dev/null)"
sfarsit_test
