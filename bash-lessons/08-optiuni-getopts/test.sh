#!/bin/bash
source "$(dirname "$0")/../lib/test_lib.sh"
incepe_test "08 - optiuni"
cd "$DIR_CANDIDAT" || exit 1

cere_script backup.sh
verifica_egal "backup -s a -d b" "backup: a -> b" "$(bash ./backup.sh -s a -d b 2>&1)"
verifica_egal "backup -d b -s a (ordine inversa)" "backup: a -> b" "$(bash ./backup.sh -d b -s a 2>&1)"
verifica_egal "backup -v" $'verbose: activ\nbackup: /home -> /mnt/usb' "$(bash ./backup.sh -v -s /home -d /mnt/usb 2>&1)"
verifica_egal "backup -n" $'backup: a -> b\nmod: simulare' "$(bash ./backup.sh -n -s a -d b 2>&1)"
verifica_egal "backup -nv" $'verbose: activ\nbackup: a -> b\nmod: simulare' "$(bash ./backup.sh -nv -s a -d b 2>&1)"
err="$(bash ./backup.sh -s a 2>&1 >/dev/null)"; cod=$?
verifica_contine "backup fara -d: mesaj" "obligatoriu" "$err"
verifica_cod_iesire "backup fara -d: cod 2" 2 $cod
err="$(bash ./backup.sh -x -s a -d b 2>&1 >/dev/null)"; cod=$?
verifica_contine "backup -x: mesaj" "necunoscuta" "$err"
verifica_cod_iesire "backup -x: cod 2" 2 $cod
bash ./backup.sh -s a -d b >/dev/null 2>&1; verifica_cod_iesire "backup ok: cod 0" 0 $?

cere_script suma.sh
verifica_egal "suma 1 2 3" 6 "$(bash ./suma.sh 1 2 3)"
verifica_egal "suma -m 2 1 2 3" 12 "$(bash ./suma.sh -m 2 1 2 3)"
verifica_egal "suma -m 10 5" 50 "$(bash ./suma.sh -m 10 5)"
sfarsit_test
