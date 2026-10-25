#!/bin/bash
source "$(dirname "$0")/../lib/test_lib.sh"
incepe_test "06 - parametri si expansiuni"
cd "$DIR_CANDIDAT" || exit 1

cere_script cale.sh
verifica_egal "cale /a/b/zbor.tar.gz" $'dir: /a/b\nfisier: zbor.tar.gz\nbaza: zbor\next: tar.gz' "$(bash ./cale.sh /a/b/zbor.tar.gz)"
verifica_egal "cale /home/ubuntu/notite.md" $'dir: /home/ubuntu\nfisier: notite.md\nbaza: notite\next: md' "$(bash ./cale.sh /home/ubuntu/notite.md)"

cere_script argumente.sh
verifica_egal "argumente a b 'c d'" $'numar: 3\n1: a\n2: b\n3: c d' "$(bash ./argumente.sh a b "c d")"
verifica_egal "argumente fara nimic" "numar: 0" "$(bash ./argumente.sh)"

cere_script redenumeste.sh
verifica_egal "redenumeste txt md" $'a.txt -> a.md\nnote.txt -> note.md' "$(bash ./redenumeste.sh txt md a.txt b.csv note.txt)"
verifica_egal "redenumeste fara potriviri" "" "$(bash ./redenumeste.sh txt md x.c y.h)"

cere_script cere.sh
verifica_egal "cere cu argument" "ok: zbor" "$(bash ./cere.sh zbor 2>/dev/null)"
err="$(bash ./cere.sh 2>&1 >/dev/null)"; cod=$?
verifica_contine "cere fara argument: mesaj pe stderr" "lipseste" "$err"
[[ $cod -ne 0 ]]; verifica_cod_iesire "cere fara argument: cod != 0" 0 $?
sfarsit_test
