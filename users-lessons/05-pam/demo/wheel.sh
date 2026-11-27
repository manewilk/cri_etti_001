#!/bin/bash
source "$(dirname "$0")/../../lib/laborator.sh"; doar_in_laborator
A=demo_ana; B=demo_dan; P='Zbor-Liber-2026'
curata() {
    [[ -f /etc/pam.d/su.demo-backup ]] && sudo mv /etc/pam.d/su.demo-backup /etc/pam.d/su
    sudo userdel -r $A; sudo userdel -r $B; sudo groupdel wheel
} &>/dev/null
curata; trap curata EXIT
sudo useradd -m -s /bin/bash $A; sudo useradd -m -s /bin/bash $B
echo "$A:$P" | sudo chpasswd; echo "$B:$P" | sudo chpasswd
incearca() { echo "$P" | sudo -u $B su $A -c 'echo "  reusit: sunt $(whoami)"' 2>&1 | sed 's/^Password: //; s/^/  /'; }

echo "$B stie parola lui $A. Incearca: su $A"
echo "--- 1. PAM implicit: parola corecta e de ajuns"
incearca

echo "--- 2. activez pam_wheel in /etc/pam.d/su (cu backup!)"
sudo cp -p /etc/pam.d/su /etc/pam.d/su.demo-backup
sudo groupadd wheel
sudo sed -i -E 's/^#[[:space:]]*(auth[[:space:]]+required[[:space:]]+pam_wheel\.so)[[:space:]]*$/\1/' /etc/pam.d/su
grep -n '^auth' /etc/pam.d/su | sed 's/^/    /'
echo "    aceeasi parola corecta, dar $B nu e in grupul wheel:"
incearca

echo "--- 3. il adaug pe $B in wheel"
sudo usermod -aG wheel $B
incearca

echo "--- 4. restaurez /etc/pam.d/su din backup (trap EXIT)"
