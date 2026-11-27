#!/bin/bash
source "$(dirname "$0")/../lib/test_lib.sh"
incepe_test "08 - SSH si jurnale"
cd "$DIR_CANDIDAT" || exit 1
D="$DIR_LECTIE/date"
W=$(mktemp -d); trap 'rm -rf "$W"' EXIT
numara() { grep -Ec "$1" "$2"; }

cere_script cheie.sh
out="$(bash ./cheie.sh "$W/chei" 2>/dev/null)"
verifica_fisier_exista "cheia privata exista" "$W/chei/id_ed25519"
verifica_fisier_exista "cheia publica exista" "$W/chei/id_ed25519.pub"
verifica_regex "cheia publica e ed25519, cu comentariul etti-lab" '^ssh-ed25519 [A-Za-z0-9+/=]+ etti-lab$' "$(cat "$W/chei/id_ed25519.pub" 2>/dev/null)"
verifica_egal "cheia privata are 600" 600 "$(stat -c %a "$W/chei/id_ed25519" 2>/dev/null)"
verifica_contine "afiseaza amprenta" "SHA256:" "$out"
ssh-keygen -y -P '' -f "$W/chei/id_ed25519" >/dev/null 2>&1; verifica_cod_iesire "cheia nu are passphrase" 0 $?
inainte="$(cat "$W/chei/id_ed25519.pub" 2>/dev/null)"
out2="$(bash ./cheie.sh "$W/chei" 2>/dev/null </dev/null)"
verifica_egal "a doua rulare nu suprascrie cheia" "$inainte" "$(cat "$W/chei/id_ed25519.pub" 2>/dev/null)"
verifica_egal "a doua rulare afiseaza aceeasi amprenta" "$out" "$out2"

cere_script autorizeaza.sh
ssh-keygen -q -t ed25519 -N '' -C alta -f "$W/alta"
mkdir "$W/home"
bash ./autorizeaza.sh "$W/chei/id_ed25519.pub" "$W/home" >/dev/null 2>&1
bash ./autorizeaza.sh "$W/alta.pub" "$W/home" >/dev/null 2>&1
bash ./autorizeaza.sh "$W/chei/id_ed25519.pub" "$W/home" >/dev/null 2>&1
ak="$W/home/.ssh/authorized_keys"
verifica_egal ".ssh are 700" 700 "$(stat -c %a "$W/home/.ssh" 2>/dev/null)"
verifica_egal "authorized_keys are 600" 600 "$(stat -c %a "$ak" 2>/dev/null)"
verifica_egal "doua chei diferite, fara duplicate" 2 "$(wc -l < "$ak" 2>/dev/null | tr -d ' ')"
verifica_egal "prima cheie e prezenta, intreaga" 1 "$(grep -cxF "$inainte" "$ak" 2>/dev/null)"

cere_script intareste.sh
cp "$D/sshd_config" "$W/sshd_config"
bash ./intareste.sh "$W/sshd_config" >/dev/null 2>&1; bash ./intareste.sh "$W/sshd_config" >/dev/null 2>&1
verifica_egal "PermitRootLogin no, o singura linie" 1 "$(numara '^PermitRootLogin[[:space:]]+no[[:space:]]*$' "$W/sshd_config")"
verifica_egal "nicio alta linie PermitRootLogin" 1 "$(numara '^[#[:space:]]*PermitRootLogin[[:space:]]' "$W/sshd_config")"
verifica_egal "PasswordAuthentication no, o singura linie" 1 "$(numara '^PasswordAuthentication[[:space:]]+no[[:space:]]*$' "$W/sshd_config")"
verifica_egal "nicio alta linie PasswordAuthentication" 1 "$(numara '^[#[:space:]]*PasswordAuthentication[[:space:]]' "$W/sshd_config")"
verifica_egal "optiunea e setata sus, unde era, nu la sfarsit" "#StrictModes yes" "$(grep -A1 '^PermitRootLogin' "$W/sshd_config" | sed -n 2p)"
verifica_egal "restul e neatins" 4 "$(numara '^(#Port 22|#PermitEmptyPasswords no|UsePAM yes|KbdInteractiveAuthentication no)$' "$W/sshd_config")"
verifica_egal "au disparut exact 2 linii (dublurile de la sfarsit)" $(( $(wc -l < "$D/sshd_config") - 2 )) "$(wc -l < "$W/sshd_config" | tr -d ' ')"
if [[ -x /usr/sbin/sshd ]] && sudo -n true 2>/dev/null; then
    sudo mkdir -p /run/sshd
    efectiv="$(sudo /usr/sbin/sshd -T -f "$W/sshd_config" 2>/dev/null | grep -E '^(permitrootlogin|passwordauthentication) ' | sort)"
    verifica_egal "sshd -T confirma configuratia efectiva" $'passwordauthentication no\npermitrootlogin no' "$efectiv"
fi

cere_script esuate.sh
verifica_egal "esuate.sh: top adrese" $'7 203.0.113.45\n4 203.0.113.99\n1 192.0.2.200\n1 198.51.100.23\n1 198.51.100.7' "$(bash ./esuate.sh "$D/auth.log" 2>/dev/null)"
sfarsit_test
