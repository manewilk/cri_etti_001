#!/bin/bash
source "$(dirname "$0")/../../lib/laborator.sh"; doar_in_laborator
U=demo_ana
sudo userdel -r $U &>/dev/null; sudo groupdel demo_piloti &>/dev/null

echo "--- 1. creez grupul si contul"
sudo groupadd demo_piloti
sudo useradd -m -s /bin/bash -c "Ana Pop" -G demo_piloti $U
getent passwd $U; id $U
echo "--- 2. home-ul a fost copiat din /etc/skel:"
sudo ls -la /home/$U
echo "--- 3. contul nou nu are parola (L = locked):"
sudo passwd -S $U
echo "--- 4. ii dau o parola, apoi il blochez si il deblochez"
echo "$U:Zbor-Liber-2026" | sudo chpasswd;  sudo passwd -S $U
sudo usermod -L $U;                         sudo passwd -S $U
sudo usermod -U $U;                         sudo passwd -S $U
echo "--- 5. schimb shell-ul in nologin: contul exista, dar nu se mai poate loga"
sudo usermod -s /usr/sbin/nologin $U
sudo -iu $U 2>&1 | sed 's/^/    /'
echo "--- 6. sterg contul si home-ul"
sudo userdel -r $U 2>/dev/null; sudo groupdel demo_piloti
id $U 2>&1; ls -d /home/$U 2>&1
true
