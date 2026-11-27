#!/bin/bash
d="$(dirname "$0")/../date"
echo "--- fisierul bun:"
visudo -cf "$d/bun.sudoers"; echo "    cod: $?"
echo
echo "--- fisierul stricat (visudo arata linia si coloana):"
visudo -cf "$d/stricat.sudoers"; echo "    cod: $?"
echo
echo "Daca fisierul stricat ajungea in /etc/sudoers.d/, ORICE comanda sudo ar fi raspuns:"
echo "    sudo: error in /etc/sudoers.d/... sudo: no valid sudoers sources found, quitting"
echo "si nimeni nu ar mai fi putut deveni root ca sa-l repare."
echo
echo "--- configuratia activa din container:"
sudo visudo -c
