#!/bin/bash
# Porneste un sshd de test pe portul 2222, in container, si intra in el cu cheie.
source "$(dirname "$0")/../../lib/laborator.sh"; doar_in_laborator
if [[ ! -x /usr/sbin/sshd ]]; then
    echo "sshd nu e instalat. Reconstruieste imaginea: cd etti-an1 && docker compose build" >&2; exit 1
fi
U=demo_ssh; P='Zbor-Liber-2026'; W=$(mktemp -d); CFG=$W/sshd_config; PORT=2222
curata() { [[ -f $W/sshd.pid ]] && sudo kill "$(sudo cat "$W/sshd.pid")"; sudo userdel -r $U; sudo rm -rf "$W"; } &>/dev/null
trap curata EXIT
sudo userdel -r $U &>/dev/null
sudo useradd -m -s /bin/bash $U; echo "$U:$P" | sudo chpasswd
sudo mkdir -p /run/sshd

echo "--- 1. cheia mea (client)"
ssh-keygen -q -t ed25519 -N '' -C "$(id -un)@etti-lab" -f "$W/id"
ssh-keygen -lf "$W/id.pub" | sed 's/^/  /'

echo "--- 2. cheia publica ajunge in authorized_keys al lui $U (ce face ssh-copy-id)"
sudo -u $U mkdir -m 700 /home/$U/.ssh
sudo -u $U tee /home/$U/.ssh/authorized_keys < "$W/id.pub" >/dev/null
sudo chmod 600 /home/$U/.ssh/authorized_keys
sudo ls -la /home/$U/.ssh | sed 's/^/  /'

echo "--- 3. sshd intarit: fara root, fara parole"
cat > "$CFG" <<CONF
Port $PORT
ListenAddress 127.0.0.1
PidFile $W/sshd.pid
PermitRootLogin no
PasswordAuthentication no
KbdInteractiveAuthentication no
PubkeyAuthentication yes
UsePAM yes
CONF
sed 's/^/  /' "$CFG"
sudo /usr/sbin/sshd -t -f "$CFG" && echo "  sshd -t: configuratie valida"
sudo /usr/sbin/sshd -f "$CFG" -E "$W/sshd.log"
sleep 1
OPT=(-p "$PORT" -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -o LogLevel=ERROR -o BatchMode=yes)

echo "--- 4. intru cu cheia:"
ssh "${OPT[@]}" -i "$W/id" $U@127.0.0.1 'echo "  sunt $(whoami) pe $(hostname), venit de la ${SSH_CLIENT%% *}"'
echo "--- 5. fara cheie (doar parola ar mai ramane, si e dezactivata):"
ssh "${OPT[@]}" -o PubkeyAuthentication=no $U@127.0.0.1 true 2>&1 | sed 's/^/  /'
echo "--- 6. ca root (PermitRootLogin no):"
ssh "${OPT[@]}" -i "$W/id" root@127.0.0.1 true 2>&1 | sed 's/^/  /'
echo "--- 7. ce a notat sshd in jurnal:"
sudo grep -Ei 'Accepted|refused|not allowed|Connection closed|Failed' "$W/sshd.log" | sed 's/^/  /'
