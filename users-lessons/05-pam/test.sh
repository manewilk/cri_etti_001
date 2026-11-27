#!/bin/bash
source "$(dirname "$0")/../lib/test_lib.sh"
incepe_test "05 - PAM"
cd "$DIR_CANDIDAT" || exit 1
D="$DIR_LECTIE/date"
W=$(mktemp -d); U=t05_ana
curata() { rm -rf "$W"; sudo -n rm -f /etc/security/limits.d/90-$U.conf; sudo -n userdel -r $U; } &>/dev/null
trap curata EXIT
numara() { grep -Ec "$1" "$2"; }

cere_script stiva.sh
verifica_egal "stiva.sh auth" $'pam_env.so\npam_faillock.so\npam_unix.so\npam_deny.so\npam_permit.so' "$(bash ./stiva.sh "$D/sshd.pam" auth 2>/dev/null)"
verifica_egal "stiva.sh session (fara linia comentata)" $'pam_limits.so\npam_motd.so\npam_unix.so' "$(bash ./stiva.sh "$D/sshd.pam" session 2>/dev/null)"
verifica_egal "stiva.sh account (fara @include)" $'pam_nologin.so\npam_unix.so' "$(bash ./stiva.sh "$D/sshd.pam" account 2>/dev/null)"

cere_script su_wheel.sh
cp "$D/su.pam" "$W/su"
bash ./su_wheel.sh "$W/su" >/dev/null 2>&1; bash ./su_wheel.sh "$W/su" >/dev/null 2>&1
verifica_egal "linia pam_wheel simpla e activa, o singura data" 1 "$(numara '^auth[[:space:]]+required[[:space:]]+pam_wheel\.so[[:space:]]*$' "$W/su")"
verifica_egal "varianta cu trust a ramas comentata" 1 "$(numara '^#[[:space:]]*auth[[:space:]]+sufficient[[:space:]]+pam_wheel\.so trust' "$W/su")"
verifica_egal "varianta cu deny a ramas comentata" 1 "$(numara '^#[[:space:]]*auth[[:space:]]+required[[:space:]]+pam_wheel\.so deny' "$W/su")"
verifica_egal "numarul de linii nu s-a schimbat" "$(wc -l < "$D/su.pam" | tr -d ' ')" "$(wc -l < "$W/su" | tr -d ' ')"
verifica_egal "o singura linie difera fata de original" 1 "$(diff "$D/su.pam" "$W/su" | grep -c '^>')"

cere_script calitate.sh
cp "$D/pwquality.conf" "$W/pwq"
bash ./calitate.sh "$W/pwq" >/dev/null 2>&1; bash ./calitate.sh "$W/pwq" >/dev/null 2>&1
verifica_egal "minlen = 12, o singura linie activa" 1 "$(numara '^minlen[[:space:]]*=[[:space:]]*12[[:space:]]*$' "$W/pwq")"
verifica_egal "nu a ramas alt minlen (nici comentat)" 1 "$(numara 'minlen[[:space:]]*=' "$W/pwq")"
verifica_egal "minclass = 3 adaugat, o singura data" 1 "$(numara '^minclass[[:space:]]*=[[:space:]]*3[[:space:]]*$' "$W/pwq")"
verifica_egal "restul e neatins (dcredit comentat, dictcheck activ)" 2 "$(numara '^(# dcredit = 0|dictcheck = 1)$' "$W/pwq")"
verifica_egal "o singura linie in plus" $(( $(wc -l < "$D/pwquality.conf") + 1 )) "$(wc -l < "$W/pwq" | tr -d ' ')"

cere_script limita.sh
cere_laborator
curata; sudo useradd -m -s /bin/bash $U
bash ./limita.sh $U 77 >/dev/null 2>&1
verifica_fisier_exista "fisierul din limits.d exista" "/etc/security/limits.d/90-$U.conf"
verifica_egal "pam_limits aplica limita intr-o sesiune noua" 77 "$(sudo -iu $U bash -c 'ulimit -Hu' 2>/dev/null)"
sfarsit_test
