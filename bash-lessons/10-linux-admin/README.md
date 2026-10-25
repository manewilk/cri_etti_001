# 10 - Administrare Linux de baza (LPIC 101/102 esential)

Scop: lucrurile pe care le faci pe orice server Linux in prima zi: permisiuni,
utilizatori, procese, cautare de fisiere, arhive, programare in timp. Toate
merg in container (ai `sudo` fara parola).

## Concept

**Permisiuni**: `ls -l` arata `-rwxr-x---` = tip, proprietar(rwx), grup(r-x),
altii(---). In octal: r=4 w=2 x=1, deci `rwxr-x---` = 750.

```bash
chmod 600 secret.txt        # doar proprietarul citeste/scrie
chmod 755 script.sh         # toti pot rula, doar proprietarul scrie
chmod u+x,g-w f; chmod -R o-rwx dir     # simbolic; -R recursiv
chown user:grup f           # schimba proprietar (cere root)
umask                       # ce permisiuni se SCAD la creare (022 -> fisiere 644, foldere 755)
stat -c '%a %U %G %n' f     # permisiuni octal, proprietar, grup, nume
```

Pe foldere `x` inseamna "pot intra", `r` "pot lista", `w` "pot crea/sterge".

**Utilizatori**: `/etc/passwd` (conturi), `/etc/group`, `/etc/shadow` (parole, doar root).
`id`, `whoami`, `groups`, `sudo useradd -m -s /bin/bash ana`, `sudo passwd ana`,
`sudo usermod -aG sudo ana`, `su - ana`, `sudo -u ana comanda`.

**Procese**: `ps aux`, `ps -ef`, `pstree`, `top`/`htop`, `kill`, `pkill nume`,
`nice -n 10 cmd`, `/proc/PID/`. Fiecare proces are PID, PPID (parintele), UID.

**Cautare**: `find DIR -name '*.log' -size +100k -mtime -1 -type f`,
`find . -name '*.tmp' -delete`, `find . -type f -exec wc -l {} +`,
`locate`, `which`, `type`.

**Arhive**: `tar czf arhiva.tar.gz dir/` (c=create, z=gzip, f=fisier),
`tar xzf arhiva.tar.gz` (x=extract), `tar tzf` (t=lista). `gzip`, `zip -r`, `unzip -l`.

**Spatiu**: `df -h` (discuri), `du -sh dir` (cat ocupa), `du -sh * | sort -h`.

**Cron** (programare): `crontab -e`, format `min ora zi luna zi_sapt comanda`.
`0 7 * * 1-5 /home/u/backup.sh` = 7:00, luni-vineri. In container demonul cron
nu ruleaza, dar sintaxa si `crontab -l` se pot exersa.

**Variabile de mediu**: `env`, `export PATH="$PATH:$HOME/bin"`, `~/.bashrc`
(se surseaza la fiecare shell interactiv), `echo $PATH | tr ':' '\n'`.

## Fa, nu citi

```bash
cd ~/lessons/10-linux-admin/demo
bash permisiuni.sh                 # in /tmp, ca sa nu depinda de volumul Windows
bash utilizatori.sh                # creeaza un utilizator de test cu sudo
bash procese.sh
find /etc -name '*.conf' | head; find /usr/bin -size +5M -exec ls -lh {} + | head -5
tar czf /tmp/lectii.tar.gz ~/lessons/0*; tar tzf /tmp/lectii.tar.gz | head
du -sh ~/lessons/* | sort -h | tail -3; df -h /
echo "0 7 * * 1-5 echo buna dimineata" | crontab - ; crontab -l
```

Intrebari:
- De ce `chmod 777` e aproape intotdeauna gresit?
- Ce diferenta e intre `su - ana` si `sudo -u ana bash`?
- `ps -ef | grep sleep` arata si grep-ul insusi. Cum eviti? (indiciu: `pgrep`)

## Sarcini (verificate de ./test.sh)

Scripturile primesc un folder de lucru ca `$1` (testul da un folder temporar).

1. `permisiuni.sh DIR` - creeaza in DIR: `secret.txt` cu 600, `public.sh` cu 755
   (si cu shebang bash, continut la alegere), folderul `partajat` cu 770.
2. `arhiva.sh DIR` - creeaza `DIR/arhiva.tar.gz` din folderul `DIR/date`
   (testul il populeaza) si afiseaza numarul de **fisiere** din arhiva
   (indiciu: `tar tzf ... | grep -v '/$' | wc -l`).
3. `gaseste.sh DIR` - afiseaza, sortate alfabetic, numele (fara cale) ale
   fisierelor `.log` de **peste 100 bytes** de oriunde sub DIR.
   Indicii: `find -name -size +100c -type f`, `${f##*/}` sau `-printf '%f\n'`, `sort`.
4. `procese.sh` - afiseaza `eu: USER PID` cu utilizatorul si PID-ul scriptului
   (`$$`), apoi `parinte: PPID` cu PID-ul parintelui (`$PPID`), apoi
   `procese: N` cu numarul de procese din sistem (`ps -e | wc -l`, minus antetul).

Verifica: `./test.sh`.
