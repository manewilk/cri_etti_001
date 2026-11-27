#!/bin/bash
echo "Aceeasi parola 'drona123', trei sari diferite:"
for sare in aaaaaaaa bbbbbbbb Xk3pQ9zz; do
    openssl passwd -6 -salt "$sare" drona123
done
echo
echo "Aceeasi parola, aceeasi sare -> acelasi hash (asa verifica sistemul la login):"
openssl passwd -6 -salt aaaaaaaa drona123
openssl passwd -6 -salt aaaaaaaa drona123
echo
echo "Fara sare (md5sum simplu), toti cei cu parola 'drona123' ar avea acelasi hash:"
printf 'drona123' | md5sum
printf 'drona123' | md5sum
echo "Cauta hash-ul de mai sus pe internet: e deja in tabele. De asta exista sarea."
