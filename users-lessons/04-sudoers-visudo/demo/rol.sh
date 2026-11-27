#!/bin/bash
source "$(dirname "$0")/../../lib/laborator.sh"; doar_in_laborator
U=demo_dan; G=demo_mecanici; F=/etc/sudoers.d/demo-mecanici
sudo userdel -r $U &>/dev/null; sudo groupdel $G &>/dev/null; sudo rm -f $F
sudo groupadd $G; sudo useradd -m -s /bin/bash $U

echo "(sudo -n = nu intreba parola. Un refuz apare ca 'a password is required':"
echo " fara -n, sudo ar cere parola si abia apoi ar spune 'not allowed'.)"
echo "--- $U nu e in grup: nu are voie nimic"
sudo -u $U sudo -n /usr/bin/du -sh /var/log 2>&1 | sed 's/^/  /'

echo "--- instalez regula pentru GRUP, cu reteta sigura (tmp -> visudo -cf -> install 0440)"
tmp=$(mktemp)
echo "%$G ALL=(root) NOPASSWD: /usr/bin/du -sh /var/log" > "$tmp"
visudo -cf "$tmp" && sudo install -o root -g root -m 0440 "$tmp" $F
rm -f "$tmp"; sudo ls -l $F; sudo cat $F

echo "--- tot nimic: $U inca nu e in grup"
sudo -u $U sudo -n /usr/bin/du -sh /var/log 2>&1 | sed 's/^/  /'
echo "--- il adaug in grup (joiner): primeste rolul"
sudo usermod -aG $G $U
sudo -u $U sudo -n /usr/bin/du -sh /var/log 2>&1 | sed 's/^/  /'
echo "--- ce vede el cu sudo -l:"
sudo -u $U sudo -n -l | tail -2 | sed 's/^/  /'
echo "--- dar DOAR comanda exacta, cu exact acele argumente:"
sudo -u $U sudo -n /usr/bin/du -sh /root 2>&1 | sed 's/^/  /'
sudo -u $U sudo -n /usr/bin/cat /etc/shadow 2>&1 | sed 's/^/  /'
echo "--- il scot din grup (leaver): pierde rolul, fara sa ating sudoers"
sudo gpasswd -d $U $G >/dev/null
sudo -u $U sudo -n /usr/bin/du -sh /var/log 2>&1 | sed 's/^/  /'

sudo rm -f $F; sudo userdel -r $U 2>/dev/null; sudo groupdel $G
