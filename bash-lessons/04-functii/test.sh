#!/bin/bash
source "$(dirname "$0")/../lib/test_lib.sh"
incepe_test "04 - functii"
cd "$DIR_CANDIDAT" || exit 1
cere_script biblioteca.sh
source ./biblioteca.sh

verifica_egal "maxim 3 9" 9 "$(maxim 3 9)"
verifica_egal "maxim -2 -7" -2 "$(maxim -2 -7)"
este_numar 42;  verifica_cod_iesire "este_numar 42 -> 0" 0 $?
este_numar -5;  verifica_cod_iesire "este_numar -5 -> 0" 0 $?
este_numar 4a;  verifica_cod_iesire "este_numar 4a -> 1" 1 $?
este_numar "";  verifica_cod_iesire "este_numar '' -> 1" 1 $?
verifica_egal "este_numar nu afiseaza nimic" "" "$(este_numar 7; este_numar x)"
verifica_egal "repeta 3 hop" $'hop\nhop\nhop' "$(repeta 3 hop)"
verifica_egal "repeta 0 hop" "" "$(repeta 0 hop)"
verifica_egal "medie 2 4 9" 5 "$(medie 2 4 9)"
verifica_egal "medie 10" 10 "$(medie 10)"
x=1; maxim 5 6 >/dev/null; repeta 1 a >/dev/null; medie 1 2 >/dev/null
verifica_egal "functiile nu strica variabila globala x" 1 "$x"
sfarsit_test
