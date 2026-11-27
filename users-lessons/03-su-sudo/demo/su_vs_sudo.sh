#!/bin/bash
source "$(dirname "$0")/../../lib/laborator.sh"; doar_in_laborator
U=demo_ana; P='Zbor-Liber-2026'
sudo userdel -r $U &>/dev/null
sudo useradd -m -s /bin/bash $U; echo "$U:$P" | sudo chpasswd
cd /tmp || exit 1

echo "Sunt $(whoami) in $(pwd). Parola lui $U este $P (su o cere, noi i-o dam pe stdin)."
echo
echo "--- su $U -c ...        (parola EI; mediu amestecat, raman in folderul meu)"
echo "$P" | su $U -c 'echo "  whoami=$(whoami) HOME=$HOME pwd=$(pwd)"' 2>/dev/null
echo "--- su - $U -c ...      (parola EI; shell de login: ajung in home-ul ei)"
echo "$P" | su - $U -c 'echo "  whoami=$(whoami) HOME=$HOME pwd=$(pwd)"' 2>/dev/null
echo "--- su cu parola gresita"
echo "gresit" | su $U -c whoami 2>&1 | sed 's/^/  /'
echo
echo "--- sudo -u $U ...      (parola MEA, aici niciuna; raman in folderul meu)"
sudo -u $U sh -c 'echo "  whoami=$(whoami) HOME=$HOME pwd=$(pwd)"'
echo "--- sudo -iu $U ...     (shell de login)"
sudo -iu $U sh -c 'echo "  whoami=$(whoami) HOME=$HOME pwd=$(pwd)"'
echo
echo "--- invers: are $U voie sa foloseasca sudo? (sudo -l -U $U)"
sudo -l -U $U | sed 's/^/  /'
echo "--- si su - (root)? Root nu are parola in container:"
sudo passwd -S root | sed 's/^/  /'

sudo userdel -r $U 2>/dev/null
