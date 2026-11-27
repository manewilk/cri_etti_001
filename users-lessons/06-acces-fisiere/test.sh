#!/bin/bash
source "$(dirname "$0")/../lib/test_lib.sh"
incepe_test "06 - acces la fisiere"
cd "$DIR_CANDIDAT" || exit 1
cere_laborator
A=t06_ana; B=t06_dan; C=t06_strain; G=t06_echipa; P=/srv/t06_proiect
W=$(mktemp -d /tmp/t06-XXXX); chmod 755 "$W"
curata() { sudo rm -rf $P "$W"; for u in $A $B $C; do sudo userdel -r $u; done; sudo groupdel $G; } &>/dev/null
sudo rm -rf $P; for u in $A $B $C; do sudo userdel -r $u &>/dev/null; done; sudo groupdel $G &>/dev/null
trap curata EXIT
sudo groupadd $G; for u in $A $B $C; do sudo useradd -m $u; done
sudo usermod -aG $G $A; sudo usermod -aG $G $B

cere_script partajat.sh
bash ./partajat.sh $P $G >/dev/null 2>&1
verifica_egal "folderul are 2770 root:$G" "2770 root:$G" "$(sudo stat -c '%a %U:%G' $P 2>/dev/null)"
sudo -u $A touch $P/plan.txt 2>/dev/null; verifica_cod_iesire "un membru poate crea fisiere" 0 $?
verifica_egal "fisierul nou mosteneste grupul (setgid)" "$G" "$(sudo stat -c %G $P/plan.txt 2>/dev/null)"
sudo -u $B ls $P >/dev/null 2>&1; verifica_cod_iesire "alt membru poate lista" 0 $?
sudo -u $C ls $P >/dev/null 2>&1; verifica_esec "cine nu e in grup nu poate lista" $?

cere_script acl.sh
echo "raport" > "$W/raport.txt"; chmod 640 "$W/raport.txt"
bash ./acl.sh "$W/raport.txt" $A >/dev/null 2>&1
verifica_egal "$A poate citi" "raport" "$(sudo -u $A cat "$W/raport.txt" 2>/dev/null)"
sudo -u $B cat "$W/raport.txt" >/dev/null 2>&1; verifica_esec "$B tot nu poate citi" $?
sudo -u $A bash -c "echo x >> '$W/raport.txt'" 2>/dev/null; verifica_esec "$A nu poate scrie" $?
acl="$(getfacl "$W/raport.txt" 2>/dev/null)"
verifica_contine "ACL-ul contine user:$A:r--" "user:$A:r--" "$acl"
verifica_contine "altii au ramas fara drepturi" "other::---" "$acl"
verifica_egal "proprietarul nu s-a schimbat" "$(id -un)" "$(stat -c %U "$W/raport.txt")"

cere_script suid.sh
mkdir -p "$W/bin/sub"
for f in a b c sub/d; do echo x > "$W/bin/$f"; done
chmod 4755 "$W/bin/a"; chmod 755 "$W/bin/b"; chmod 2755 "$W/bin/c"; chmod 6755 "$W/bin/sub/d"
verifica_egal "suid.sh: doar fisierele cu SUID" "$W/bin/a"$'\n'"$W/bin/sub/d" "$(bash ./suid.sh "$W/bin" 2>/dev/null)"

cere_script umask_sigur.sh
mkdir "$W/u"; bash ./umask_sigur.sh "$W/u" >/dev/null 2>&1
verifica_egal "privat.txt are 640" 640 "$(stat -c %a "$W/u/privat.txt" 2>/dev/null)"
verifica_egal "folderul d are 750" 750 "$(stat -c %a "$W/u/d" 2>/dev/null)"
grep -q chmod ./umask_sigur.sh; verifica_esec "scriptul nu foloseste chmod" $?
sfarsit_test
