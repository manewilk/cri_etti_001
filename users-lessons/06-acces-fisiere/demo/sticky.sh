#!/bin/bash
source "$(dirname "$0")/../../lib/laborator.sh"; doar_in_laborator
A=demo_ana; B=demo_dan
curata() { sudo rm -rf /tmp/demo_fara /tmp/demo_sticky; sudo userdel -r $A; sudo userdel -r $B; } &>/dev/null
curata
sudo useradd -m $A; sudo useradd -m $B

echo "=== folder 777 fara sticky: w pe folder = poti sterge ORICE din el"
sudo mkdir /tmp/demo_fara; sudo chmod 777 /tmp/demo_fara
sudo -u $A touch /tmp/demo_fara/al_anei.txt
sudo -u $B rm -f /tmp/demo_fara/al_anei.txt && echo "    $B a sters fisierul anei"

echo "=== folder 1777 (sticky), ca /tmp: stergi doar ce e al tau"
sudo mkdir /tmp/demo_sticky; sudo chmod 1777 /tmp/demo_sticky; ls -ld /tmp/demo_sticky
sudo -u $A touch /tmp/demo_sticky/al_anei.txt
sudo -u $B rm -f /tmp/demo_sticky/al_anei.txt 2>&1 | sed 's/^/    /'
sudo -u $A rm -f /tmp/demo_sticky/al_anei.txt && echo "    $A si-a sters propriul fisier"
ls -ld /tmp
curata
