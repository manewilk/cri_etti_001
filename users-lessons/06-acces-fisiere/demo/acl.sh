#!/bin/bash
source "$(dirname "$0")/../../lib/laborator.sh"; doar_in_laborator
A=demo_mara; B=demo_ion
D=$(mktemp -d /tmp/acl-XXXX); chmod 755 "$D"; f=$D/raport.txt
curata() { rm -rf "$D"; sudo userdel -r $A; sudo userdel -r $B; } &>/dev/null
trap curata EXIT
sudo userdel -r $A &>/dev/null; sudo userdel -r $B &>/dev/null
sudo useradd -m $A; sudo useradd -m $B

echo "raport confidential" > "$f"; chmod 640 "$f"
echo "--- fisier 640: nici $A, nici $B nu il pot citi"
ls -l "$f"
sudo -u $A cat "$f" 2>&1 | sed 's/^/    /'
echo "--- setfacl -m u:$A:r  (doar ea, doar citire)"
setfacl -m u:$A:r "$f"
ls -l "$f"; echo "    ^ observa + de la sfarsit"
getfacl "$f" 2>/dev/null | sed 's/^/    /'
echo "--- $A citeste, $B tot nu:"
sudo -u $A cat "$f" | sed 's/^/    /'
sudo -u $B cat "$f" 2>&1 | sed 's/^/    /'
echo "--- $A nu poate scrie (are doar r):"
sudo -u $A bash -c "echo x >> '$f'" 2>&1 | sed 's/^/    /'
echo "--- setfacl -b sterge ACL-ul"
setfacl -b "$f"; ls -l "$f"
