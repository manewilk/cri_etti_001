#!/bin/bash
source "$(dirname "$0")/../../lib/laborator.sh"; doar_in_laborator
f=/etc/demo_redirectare.conf
echo "--- incerc: sudo echo mod=test > $f"
# shellcheck disable=SC2024  # greseala e intentionata: asta e lectia
sudo echo "mod=test" > $f
echo "    cod de iesire: $?  (shell-ul MEU a incercat sa deschida fisierul, nu sudo)"
echo "--- corect: echo mod=test | sudo tee $f"
echo "mod=test" | sudo tee $f >/dev/null
ls -l $f; cat $f
echo "--- adaugare la sfarsit: tee -a"
echo "nivel=2" | sudo tee -a $f >/dev/null; cat $f
echo "--- alternativa: tot pipeline-ul intr-un shell de root"
sudo sh -c "echo altfel=da >> $f"; cat $f
sudo rm -f $f
