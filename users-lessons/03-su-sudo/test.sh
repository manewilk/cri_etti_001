#!/bin/bash
source "$(dirname "$0")/../lib/test_lib.sh"
incepe_test "03 - su vs sudo"
cd "$DIR_CANDIDAT" || exit 1
cere_laborator
U=t03_ana; eu=$(id -un)
W=$(mktemp -d); chmod 755 "$W"       # copie citibila de toti, ca sa o poata rula si $U
curata() { sudo userdel -r $U; sudo rm -rf "$W" /etc/t03_*; } &>/dev/null
sudo userdel -r $U &>/dev/null; trap curata EXIT
sudo useradd -m -s /bin/bash $U

cere_script cine.sh
cp ./cine.sh "$W/cine.sh"; chmod 644 "$W/cine.sh"
verifica_egal "cine.sh rulat normal" "efectiv: $eu"$'\n'"chemat_de: $eu"$'\n'"prin_sudo: nu" "$(bash "$W/cine.sh" 2>/dev/null)"
verifica_egal "cine.sh cu sudo" $'efectiv: root\n'"chemat_de: $eu"$'\nprin_sudo: da' "$(sudo bash "$W/cine.sh" 2>/dev/null)"
verifica_egal "cine.sh cu sudo -u $U" "efectiv: $U"$'\n'"chemat_de: $eu"$'\nprin_sudo: da' "$(sudo -u $U bash "$W/cine.sh" 2>/dev/null)"

cere_script doar_root.sh
cp ./doar_root.sh "$W/doar_root.sh"
out="$(bash "$W/doar_root.sh" 2>/dev/null)"; cod=$?
verifica_cod_iesire "doar_root.sh ca om: cod 1" 1 $cod
verifica_egal "doar_root.sh ca om: nimic pe stdout" "" "$out"
verifica_contine "doar_root.sh ca om: mesaj pe stderr" "trebuie rulat ca root" "$(bash "$W/doar_root.sh" 2>&1 >/dev/null)"
verifica_egal "doar_root.sh cu sudo" "ok root" "$(sudo bash "$W/doar_root.sh" 2>/dev/null)"

cere_script scrie_root.sh
R=$(sudo mktemp -d /etc/t03_XXXX); sudo chmod 755 "$R"
out="$(bash ./scrie_root.sh "$R/drona.conf" "model = quad 5inch" 2>&1)"
verifica_egal "scrie_root.sh nu afiseaza nimic" "" "$out"
verifica_egal "fisierul are continutul cerut" "model = quad 5inch" "$(cat "$R/drona.conf" 2>/dev/null)"
verifica_egal "fisierul e al lui root" "root" "$(stat -c %U "$R/drona.conf" 2>/dev/null)"

cere_script ca_user.sh
verifica_egal "ca_user.sh: nume, HOME si pwd ale lui $U" "$U"$'\n'"/home/$U"$'\n'"/home/$U" "$(bash ./ca_user.sh $U 2>/dev/null)"

sfarsit_test
