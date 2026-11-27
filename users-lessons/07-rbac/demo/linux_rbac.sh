#!/bin/bash
source "$(dirname "$0")/../../lib/laborator.sh"; doar_in_laborator
U=demo_mara; R1=demo_pilot; R2=demo_instructor; F=/etc/sudoers.d/demo-roluri
curata() { sudo rm -f $F; sudo userdel -r $U; sudo groupdel $R1; sudo groupdel $R2; } &>/dev/null
curata
poate() {   # descriere, comanda...
    local d=$1; shift
    if sudo -u $U sudo -n "$@" &>/dev/null; then echo "    PERMIS   $d"; else echo "    REFUZAT  $d"; fi
}
stare() { echo "  $U are rolurile: $(id -nG $U | tr ' ' '\n' | grep '^demo_' | grep -v "^$U$" | tr '\n' ' ')"
          poate "pilot: vede spatiul ocupat de loguri"  /usr/bin/du -sh /var/log
          poate "instructor: vede linia lui root din shadow"  /usr/bin/getent shadow root; }

echo "=== Definesc rolurile (o singura data): grup + reguli sudoers pe grup"
sudo groupadd $R1; sudo groupadd $R2
tmp=$(mktemp)
cat > "$tmp" <<REGULI
%$R1 ALL=(root) NOPASSWD: /usr/bin/du -sh /var/log
%$R2 ALL=(root) NOPASSWD: /usr/bin/getent shadow root
REGULI
visudo -cf "$tmp" >/dev/null && sudo install -o root -g root -m 0440 "$tmp" $F; rm -f "$tmp"
sudo cat $F | sed 's/^/  /'

echo "=== JOINER: $U e angajata ca pilot"
sudo useradd -m -s /bin/bash -G $R1 $U; stare
echo "=== MOVER: devine instructor. Adaug rolul nou SI il scot pe cel vechi"
sudo usermod -aG $R2 $U; sudo gpasswd -d $U $R1 >/dev/null; stare
echo "=== LEAVER: pleaca din club. Blochez contul si scot toate rolurile"
sudo usermod -L -G "" $U; stare
echo
echo "Fisierul sudoers nu a fost atins dupa definirea rolurilor. S-a schimbat doar cine e in ce grup."
curata
