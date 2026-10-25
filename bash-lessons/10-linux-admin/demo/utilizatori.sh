#!/bin/bash
echo "eu: $(id)"
echo "--- creez utilizatorul ana (daca nu exista)"
id ana &>/dev/null || sudo useradd -m -s /bin/bash ana
grep '^ana:' /etc/passwd
echo "--- ce vede ana:"
sudo -u ana bash -c 'whoami; echo HOME=$HOME; ls -ld ~'
echo "--- ana nu poate citi /etc/shadow, root da:"
sudo -u ana cat /etc/shadow 2>&1 | head -1
sudo head -1 /etc/shadow | cut -d: -f1
echo "--- grupuri: o adaug in grupul 'adm'"
sudo usermod -aG adm ana; id ana
echo "--- sterg utilizatorul de test"
sudo userdel -r ana 2>/dev/null; id ana 2>&1
