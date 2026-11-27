#!/bin/bash
source "$(dirname "$0")/../lib/test_lib.sh"
incepe_test "02 - parole si hash-uri"
cd "$DIR_CANDIDAT" || exit 1
D="$DIR_LECTIE/date"

cere_script algoritmi.sh
asteptat=$'ana: yescrypt\ndan: md5\nfost: blocat\nion: sha256\nmara: sha512\noaspete: fara-parola\ntelemetrie: blocat\nvechi: md5\nweb: bcrypt'
verifica_egal "algoritmi.sh recunoaste toate prefixele" "$asteptat" "$(bash ./algoritmi.sh "$D/shadow" 2>/dev/null)"

cere_script slabe.sh
verifica_egal "slabe.sh: md5 si fara parola" $'dan\noaspete\nvechi' "$(bash ./slabe.sh "$D/shadow" 2>/dev/null)"

cere_script hash.sh
verifica_egal "hash.sh: sha512 cu sarea data" \
    '$6$Rt5yU8iO$8kKG8lxsi0WlA7Ljax/UQBwDcatRdTRLWIKtn8zQ2Z9ejfSZfIkPI2Zxl/V8kgVbHELc3R/aLZqpTqUhBSCrD1' \
    "$(bash ./hash.sh parola Rt5yU8iO 2>/dev/null)"
verifica_regex "hash.sh: alta sare, alt hash" '^\$6\$altasare\$' "$(bash ./hash.sh parola altasare 2>/dev/null)"

cere_script sparge.sh
out="$(bash ./sparge.sh "$D/shadow" dan "$D/parole_frecvente.txt" 2>/dev/null)"; cod=$?
verifica_egal "sparge.sh gaseste parola lui dan" "parola: drona123" "$out"
verifica_cod_iesire "sparge.sh gasit: cod 0" 0 $cod
out="$(bash ./sparge.sh "$D/shadow" vechi "$D/parole_frecvente.txt" 2>/dev/null)"; cod=$?
verifica_egal "sparge.sh: parola lui vechi nu e in lista" "negasit" "$out"
verifica_cod_iesire "sparge.sh negasit: cod 1" 1 $cod
bash ./sparge.sh "$D/shadow" mara "$D/parole_frecvente.txt" >/dev/null 2>&1
verifica_cod_iesire "sparge.sh pe hash sha512: cod 2" 2 $?

cere_script politica.sh
cere_laborator
U=t02_ana
curata() { sudo userdel -r $U; } &>/dev/null
curata; trap curata EXIT
sudo useradd -m $U
bash ./politica.sh $U >/dev/null 2>&1
IFS=: read -r _ _ _ min max avert _ <<< "$(sudo getent shadow $U)"
verifica_egal "varsta maxima 90" 90 "$max"
verifica_egal "varsta minima 1" 1 "$min"
verifica_egal "avertizare 14" 14 "$avert"
sfarsit_test
