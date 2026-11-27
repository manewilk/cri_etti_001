#!/bin/bash
# Afiseaza linia din passwd a unui utilizator, camp cu camp.
u=${1:-$(id -un)}
linie=$(getent passwd "$u") || { echo "nu exista: $u" >&2; exit 1; }
IFS=: read -r nume parola uid gid gecos home shell <<< "$linie"
echo "linia bruta : $linie"
echo "login       : $nume"
echo "parola      : $parola   (x = hash-ul e in /etc/shadow)"
echo "UID         : $uid"
echo "GID primar  : $gid ($(getent group "$gid" | cut -d: -f1))"
echo "comentariu  : $gecos"
echo "home        : $home"
echo "shell       : $shell"
echo "grupuri     : $(id -nG "$u")"
