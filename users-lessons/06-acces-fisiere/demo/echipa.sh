#!/bin/bash
source "$(dirname "$0")/../../lib/laborator.sh"; doar_in_laborator
A=demo_ana; B=demo_dan; C=demo_strain; G=demo_proiect; D=/srv/demo_proiect
curata() { sudo rm -rf $D ${D}_gresit; sudo userdel -r $A; sudo userdel -r $B; sudo userdel -r $C; sudo groupdel $G; } &>/dev/null
curata
sudo groupadd $G
for u in $A $B $C; do sudo useradd -m -s /bin/bash $u; done
sudo usermod -aG $G $A; sudo usermod -aG $G $B

echo "=== Varianta gresita: folder 770 al grupului, FARA setgid"
sudo mkdir ${D}_gresit; sudo chown root:$G ${D}_gresit; sudo chmod 770 ${D}_gresit
sudo -u $A bash -c "echo 'plan de zbor' > ${D}_gresit/plan.txt"
ls -l ${D}_gresit/plan.txt 2>/dev/null || sudo ls -l ${D}_gresit/plan.txt
echo "    grupul fisierului e grupul primar al anei. $B incearca sa scrie:"
sudo -u $B bash -c "echo 'modificat' >> ${D}_gresit/plan.txt" 2>&1 | sed 's/^/    /'

echo
echo "=== Varianta corecta: 2770 (setgid) + umask 002 pentru membri"
sudo mkdir $D; sudo chown root:$G $D; sudo chmod 2770 $D
sudo ls -ld $D
sudo -u $A bash -c "umask 002; echo 'plan de zbor' > $D/plan.txt"
sudo ls -l $D/plan.txt
echo "    grupul a fost mostenit de la folder. $B scrie:"
sudo -u $B bash -c "echo 'modificat de dan' >> $D/plan.txt" && sudo cat $D/plan.txt | sed 's/^/    /'
echo "    $C (nu e in grup) incearca sa listeze:"
sudo -u $C ls $D 2>&1 | sed 's/^/    /'
echo "    si subfolderele mostenesc setgid:"
sudo -u $A mkdir $D/loguri; sudo ls -ld $D/loguri | sed 's/^/    /'
curata
