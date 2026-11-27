#!/bin/bash
source "$(dirname "$0")/../lib/test_lib.sh"
incepe_test "09 - proiect onboarding"
cd "$DIR_CANDIDAT" || exit 1
cere_laborator
A=t09_ana; B=t09_dan; C=t09_mara; RP=t09_pilot; RM=t09_mecanic; RI=t09_instructor; ARH=/srv/t09_arhiva
W=$(mktemp -d)
curata() { sudo rm -rf $ARH "$W"; for u in $A $B $C; do sudo userdel -r $u; done; for g in $RP $RM $RI $A $B $C; do sudo groupdel $g; done; } &>/dev/null
curata; W=$(mktemp -d); trap curata EXIT
# ultima linie fara newline si cu \r, ca un fisier salvat pe Windows
printf 'user,nume,rol\n%s,Ana Pop,%s\n\n# comentariu\n%s,Dan Ionescu,%s\n%s,Mara Stan,%s\r\n%s,Mara Stan,%s\r' \
    $A $RP $B $RM $C $RI $C $RP > "$W/echipa.csv"

cere_script onboard.sh
out="$(bash ./onboard.sh "$W/echipa.csv" 2>/dev/null)"; cod=$?
verifica_cod_iesire "onboard.sh: cod 0" 0 $cod
verifica_egal "onboard.sh: ce afiseaza" "creat: $A ($RP)"$'\n'"creat: $B ($RM)"$'\n'"creat: $C ($RI)"$'\n'"exista: $C ($RP)" "$out"
IFS=: read -r _ _ _ _ gecos home shell <<< "$(getent passwd $A)"
verifica_egal "numele complet e in comentariu" "Ana Pop" "$gecos"
verifica_egal "shell /bin/bash" "/bin/bash" "$shell"
verifica_egal "home cu permisiuni 750" 750 "$(sudo stat -c %a /home/$A 2>/dev/null)"
verifica_contine "$A are rolul $RP" " $RP " " $(id -nG $A 2>/dev/null) "
verifica_egal "$C are ambele roluri (CSV cu \\r si fara newline final)" "$RI $RP" "$(id -nG $C 2>/dev/null | tr ' ' '\n' | grep -E "^($RI|$RP)$" | sort | paste -sd' ' -)"
IFS=: read -r _ _ schimbata _ max _ <<< "$(sudo getent shadow $A)"
verifica_egal "parola expira la 90 de zile" 90 "$max"
verifica_egal "parola trebuie schimbata la primul login" 0 "$schimbata"
verifica_egal "contul nou e blocat (fara parola)" "L" "$(sudo passwd -S $A 2>/dev/null | awk '{print $2}')"
sudo usermod -aG adm $A
out="$(bash ./onboard.sh "$W/echipa.csv" 2>/dev/null)"; cod=$?
verifica_cod_iesire "a doua rulare (idempotent): cod 0" 0 $cod
verifica_egal "a doua rulare: toti exista" 4 "$(printf '%s\n' "$out" | grep -c '^exista: ')"
verifica_contine "a doua rulare nu strica celelalte grupuri" " adm " " $(id -nG $A 2>/dev/null) "
sudo gpasswd -d $A adm &>/dev/null

cere_script audit.sh
echo "$B:Zbor-Liber-2026" | sudo chpasswd
raport="$(bash ./audit.sh 2>/dev/null)"
verifica_egal "audit: $A blocat, cu rolul lui" "$A:$RP:blocat" "$(printf '%s\n' "$raport" | grep "^$A:")"
verifica_egal "audit: $B activ dupa ce a primit parola" "$B:$RM:activ" "$(printf '%s\n' "$raport" | grep "^$B:")"
verifica_egal "audit: $C cu doua roluri, sortate" "$C:$RI,$RP:blocat" "$(printf '%s\n' "$raport" | grep "^$C:")"
verifica_egal "audit: sortat dupa nume" "$(printf '%s\n' "$raport" | LC_ALL=C sort -t: -k1,1)" "$raport"
printf '%s\n' "$raport" | grep -q '^root:'; verifica_esec "audit: root nu apare (nu e om)" $?

cere_script offboard.sh
echo "jurnal de zbor" | sudo tee /home/$B/zbor.txt >/dev/null
uid_inainte=$(id -u $B)
out="$(bash ./offboard.sh $B $ARH 2>/dev/null)"; cod=$?
verifica_egal "offboard.sh: ce afiseaza" "dezactivat: $B" "$out"; verifica_cod_iesire "offboard.sh: cod 0" 0 $cod
verifica_egal "contul exista in continuare, cu acelasi UID" "$uid_inainte" "$(id -u $B 2>/dev/null)"
verifica_egal "parola blocata" "L" "$(sudo passwd -S $B 2>/dev/null | awk '{print $2}')"
verifica_egal "shell nologin" "/usr/sbin/nologin" "$(getent passwd $B | cut -d: -f7)"
verifica_egal "cont expirat (campul 8 din shadow)" 1 "$(sudo getent shadow $B | cut -d: -f8)"
verifica_egal "scos din toate grupurile suplimentare" "$B" "$(id -nG $B 2>/dev/null)"
verifica_contine "arhiva contine fisierele lui" "$B/zbor.txt" "$(sudo tar tzf $ARH/$B.tar.gz 2>/dev/null)"
verifica_egal "arhiva: 600, a lui root" "600 root" "$(sudo stat -c '%a %U' $ARH/$B.tar.gz 2>/dev/null)"
verifica_egal "audit dupa offboard" "$B::blocat" "$(bash ./audit.sh 2>/dev/null | grep "^$B:")"
bash ./offboard.sh t09_nimeni $ARH >/dev/null 2>&1; verifica_cod_iesire "offboard pe cont inexistent: cod 1" 1 $?
sfarsit_test
