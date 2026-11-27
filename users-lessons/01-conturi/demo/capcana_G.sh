#!/bin/bash
source "$(dirname "$0")/../../lib/laborator.sh"; doar_in_laborator
U=demo_dan
sudo userdel -r $U &>/dev/null
for g in demo_a demo_b demo_c; do sudo groupdel $g &>/dev/null; sudo groupadd $g; done

sudo useradd -m -G demo_a,demo_b $U
echo "initial:              $(id -nG $U)"
sudo usermod -aG demo_c $U
echo "dupa usermod -aG c:   $(id -nG $U)     <- a fost ADAUGAT"
sudo usermod -G demo_c $U
echo "dupa usermod -G c:    $(id -nG $U)     <- a si b au DISPARUT"
echo
echo "Pe un server real, asa isi pierd oamenii accesul la sudo."

sudo userdel -r $U 2>/dev/null
for g in demo_a demo_b demo_c; do sudo groupdel $g; done
