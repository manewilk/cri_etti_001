#!/bin/bash
source "$(dirname "$0")/../lib/test_lib.sh"
incepe_test "10 - linux admin"
cd "$DIR_CANDIDAT" || exit 1
W=$(mktemp -d)

cere_script permisiuni.sh
bash ./permisiuni.sh "$W" >/dev/null 2>&1
verifica_egal "secret.txt 600" 600 "$(stat -c %a "$W/secret.txt" 2>/dev/null)"
verifica_egal "public.sh 755" 755 "$(stat -c %a "$W/public.sh" 2>/dev/null)"
verifica_egal "public.sh are shebang" "#!/bin/bash" "$(head -1 "$W/public.sh" 2>/dev/null)"
verifica_egal "partajat 770" 770 "$(stat -c %a "$W/partajat" 2>/dev/null)"

cere_script arhiva.sh
mkdir -p "$W/date/sub"; echo a > "$W/date/a.txt"; echo b > "$W/date/b.txt"; echo c > "$W/date/sub/c.txt"
verifica_egal "arhiva.sh afiseaza 3 fisiere" 3 "$(bash ./arhiva.sh "$W" 2>/dev/null)"
verifica_fisier_exista "arhiva.tar.gz exista" "$W/arhiva.tar.gz"
verifica_contine "arhiva contine sub/c.txt" "date/sub/c.txt" "$(tar tzf "$W/arhiva.tar.gz" 2>/dev/null)"

cere_script gaseste.sh
mkdir -p "$W/loguri/adanc"
head -c 50 /dev/zero | tr '\0' x > "$W/loguri/mic.log"
head -c 500 /dev/zero | tr '\0' x > "$W/loguri/zbor.log"
head -c 300 /dev/zero | tr '\0' x > "$W/loguri/adanc/crash.log"
head -c 900 /dev/zero | tr '\0' x > "$W/loguri/nu.txt"
verifica_egal "gaseste.sh: 2 loguri mari, sortate" $'crash.log\nzbor.log' "$(bash ./gaseste.sh "$W" 2>/dev/null)"

cere_script procese.sh
out="$(bash ./procese.sh)"
verifica_regex "procese.sh linia 1" "^eu: $(whoami) [0-9]+$" "$(printf '%s\n' "$out" | sed -n 1p)"
verifica_regex "procese.sh linia 2" '^parinte: [0-9]+$' "$(printf '%s\n' "$out" | sed -n 2p)"
n="$(printf '%s\n' "$out" | sed -n 's/^procese: \([0-9]*\)$/\1/p')"
[[ -n $n && $n -gt 0 && $n -lt 100000 ]]; verifica_cod_iesire "procese.sh numar plauzibil de procese" 0 $?
rm -rf "$W"
sfarsit_test
