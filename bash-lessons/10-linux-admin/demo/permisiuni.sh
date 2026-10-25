#!/bin/bash
d=$(mktemp -d /tmp/perm-XXXX); chmod 755 "$d"; cd "$d" || exit 1   # mktemp -d face 700: altii nu ar putea intra
echo "lucrez in $d (umask curent: $(umask))"
touch implicit.txt; mkdir implicit_dir
echo "parola" > secret.txt; chmod 600 secret.txt
printf '#!/bin/bash\necho rulat\n' > script.sh; chmod 755 script.sh
chmod u+x,go-rwx implicit_dir
ls -l
echo "--- stat, in octal:"
stat -c '%a %A %U:%G %n' ./*
echo "--- ca alt utilizator (nobody) nu pot citi secret.txt:"
sudo -u nobody cat secret.txt 2>&1 || true
echo "--- dar script.sh il pot rula:"
sudo -u nobody ./script.sh
cd / && rm -rf "$d"
