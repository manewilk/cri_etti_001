#!/bin/bash
source "$(dirname "$0")/../lib/test_lib.sh"
incepe_test "04 - sudoers si visudo"
cd "$DIR_CANDIDAT" || exit 1
D="$DIR_LECTIE/date"
cere_laborator

cere_script valideaza.sh
out="$(bash ./valideaza.sh "$D/bun.sudoers" 2>&1)"; cod=$?
verifica_egal "valideaza.sh pe fisier bun" "valid" "$out"; verifica_cod_iesire "fisier bun: cod 0" 0 $cod
out="$(bash ./valideaza.sh "$D/stricat.sudoers" 2>&1)"; cod=$?
verifica_egal "valideaza.sh pe fisier stricat" "invalid" "$out"; verifica_cod_iesire "fisier stricat: cod 1" 1 $cod

cere_script periculos.sh
verifica_egal "periculos.sh: NOPASSWD pe ALL" $'%stagiari\nana' "$(bash ./periculos.sh "$D/audit.sudoers" 2>/dev/null)"

cere_script rol.sh
U=t04_dan; G=t04_ops; G2=t04_rau; F=/etc/sudoers.d/rol-$G
curata() { sudo rm -f $F /etc/sudoers.d/rol-$G2; sudo userdel -r $U; sudo groupdel $G; } &>/dev/null
curata; trap curata EXIT
sudo groupadd $G; sudo useradd -m -G $G $U
bash ./rol.sh $G /usr/bin/id "/usr/bin/du -sh /var/log" >/dev/null 2>&1; verifica_cod_iesire "rol.sh: cod 0" 0 $?
verifica_egal "fragmentul are permisiuni 440" 440 "$(sudo stat -c %a $F 2>/dev/null)"
verifica_egal "fragmentul e al lui root" "root:root" "$(sudo stat -c %U:%G $F 2>/dev/null)"
sudo visudo -c >/dev/null 2>&1; verifica_cod_iesire "toata configuratia sudo e inca valida" 0 $?
verifica_egal "membrul grupului poate rula /usr/bin/id ca root" 0 "$(sudo -u $U sudo -n /usr/bin/id -u 2>/dev/null)"
sudo -u $U sudo -n /usr/bin/du -sh /var/log >/dev/null 2>&1; verifica_cod_iesire "poate rula du cu argumentele exacte" 0 $?
sudo -u $U sudo -n /usr/bin/du -sh /root >/dev/null 2>&1; verifica_esec "nu poate rula du cu alte argumente" $?
sudo -u $U sudo -n /usr/bin/cat /etc/shadow >/dev/null 2>&1; verifica_esec "nu poate rula alta comanda" $?
bash ./rol.sh $G2 /usr/bin/id cat >/dev/null 2>&1; verifica_cod_iesire "comanda fara cale absoluta: cod 1" 1 $?
sudo test -e /etc/sudoers.d/rol-$G2; verifica_esec "la refuz nu s-a instalat nimic" $?
sfarsit_test
