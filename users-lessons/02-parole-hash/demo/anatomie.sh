#!/bin/bash
source "$(dirname "$0")/../../lib/laborator.sh"; doar_in_laborator
U=demo_parola
sudo userdel -r $U &>/dev/null
sudo useradd -m $U
echo "--- cont nou, fara parola setata:"
sudo getent shadow $U
echo "$U:Zbor-Liber-2026" | sudo chpasswd
sudo chage -M 90 -m 1 -W 14 $U
linie=$(sudo getent shadow $U)
IFS=: read -r nume hash schimbata min max avert gratie expira _ <<< "$linie"
IFS='$' read -r _ id param sare rest <<< "$hash"
echo "--- dupa chpasswd + chage:"
echo "login             : $nume"
echo "hash complet      : $hash"
echo "  algoritm (id)   : $id   (y = yescrypt, 6 = sha512, 1 = md5)"
echo "  parametri/sare  : $param / $sare"
echo "ultima schimbare  : $schimbata zile de la 1970 = $(date -d "1970-01-01 +$schimbata days" +%F)"
echo "varsta minima     : $min"
echo "varsta maxima     : $max"
echo "avertizare        : $avert"
echo "gratie / expirare : '${gratie}' / '${expira}'"
echo "--- acelasi lucru, tradus de chage -l:"
sudo chage -l $U
echo "--- blocat (apare ! in fata hash-ului):"
sudo passwd -l $U >/dev/null; sudo getent shadow $U | cut -d: -f2 | cut -c1-12
sudo userdel -r $U 2>/dev/null
