#!/bin/bash
source "$(dirname "$0")/../../lib/laborator.sh"; doar_in_laborator
U=demo_limita; F=/etc/security/limits.d/90-$U.conf
sudo userdel -r $U &>/dev/null; sudo rm -f $F
sudo useradd -m -s /bin/bash $U

echo "--- sudo are pam_limits in stiva de sesiune:"
grep -n pam_limits /etc/pam.d/sudo | sed 's/^/  /'
echo "--- inainte: limitele lui $U"
sudo -iu $U bash -c 'echo "  procese (hard): $(ulimit -Hu)   fisiere deschise (hard): $(ulimit -Hn)"'
echo "--- scriu $F"
printf '%s\n' "$U hard nproc 50" "$U hard nofile 256" | sudo tee $F | sed 's/^/  /'
echo "--- dupa: o sesiune NOUA le primeste (cele deja deschise nu)"
sudo -iu $U bash -c 'echo "  procese (hard): $(ulimit -Hu)   fisiere deschise (hard): $(ulimit -Hn)"'
echo "--- utilizatorul nu isi poate ridica singur o limita hard:"
sudo -iu $U bash -c 'ulimit -Hn 4096' 2>&1 | sed 's/^/  /'
echo
echo "Asa opresti un cont de serviciu sau un student sa blocheze serverul cu un fork bomb."
sudo rm -f $F; sudo userdel -r $U 2>/dev/null
