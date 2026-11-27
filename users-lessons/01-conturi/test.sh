#!/bin/bash
source "$(dirname "$0")/../lib/test_lib.sh"
incepe_test "01 - conturi"
cd "$DIR_CANDIDAT" || exit 1
cere_laborator
U=t01_ana; G=t01_piloti; G2=t01_mecanici; S=t01_telem
curata() {
    sudo userdel -r $U; sudo userdel $S; sudo groupdel $G; sudo groupdel $G2; sudo groupdel $U; sudo groupdel $S
} &>/dev/null
curata; trap curata EXIT

cere_script creeaza.sh
bash ./creeaza.sh $U $G >/dev/null 2>&1; verifica_cod_iesire "creeaza.sh: cod 0" 0 $?
IFS=: read -r _ _ uid _ gecos home shell <<< "$(getent passwd $U)"
verifica_egal "contul are shell /bin/bash" "/bin/bash" "$shell"
verifica_egal "comentariul e 'student ETTI'" "student ETTI" "$gecos"
verifica_folder_exista "home-ul a fost creat" "/home/$U"
[[ -n $uid && $uid -ge 1000 ]]; verifica_cod_iesire "UID de om (>= 1000)" 0 $?
verifica_contine "e in grupul $G" " $G " " $(id -nG $U 2>/dev/null) "
bash ./creeaza.sh $U $G2 >/dev/null 2>&1; verifica_cod_iesire "a doua rulare, alt grup: cod 0" 0 $?
grupuri=" $(id -nG $U 2>/dev/null) "
verifica_contine "a fost adaugat in $G2" " $G2 " "$grupuri"
verifica_contine "nu a pierdut $G (usermod -aG, nu -G)" " $G " "$grupuri"

cere_script serviciu.sh
bash ./serviciu.sh $S >/dev/null 2>&1; verifica_cod_iesire "serviciu.sh: cod 0" 0 $?
IFS=: read -r _ _ suid _ _ _ sshell <<< "$(getent passwd $S)"
[[ -n $suid && $suid -lt 1000 ]]; verifica_cod_iesire "cont de sistem (UID < 1000)" 0 $?
verifica_egal "shell nologin" "/usr/sbin/nologin" "$sshell"
verifica_fisier_lipseste "fara home creat" "/home/$S"
bash ./serviciu.sh $S >/dev/null 2>&1; verifica_cod_iesire "serviciu.sh a doua oara: cod 0" 0 $?

cere_script sterge.sh
verifica_egal "sterge.sh afiseaza sters" "sters: $U" "$(bash ./sterge.sh $U 2>/dev/null)"
id $U &>/dev/null; verifica_esec "contul nu mai exista" $?
verifica_fisier_lipseste "home-ul a fost sters" "/home/$U"
out="$(bash ./sterge.sh $U 2>/dev/null)"; cod=$?
verifica_egal "sterge.sh pe cont inexistent" "nu exista: $U" "$out"
verifica_cod_iesire "sterge.sh pe cont inexistent: cod 0" 0 $cod
sfarsit_test
