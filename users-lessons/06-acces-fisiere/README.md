# 06 - Acces la fisiere: grupuri, setgid, sticky, SUID, ACL, umask

Scop: sa construiesti un folder de echipa care functioneaza corect, sa dai acces
unei singure persoane fara `chmod 777`, si sa gasesti programele SUID.
60 de minute. **Doar in container.** (Permisiunile de baza `rwx` sunt in `~/lessons/10-linux-admin`.)

## Concept

Modelul clasic are trei categorii: proprietar, grup, altii. Kernelul verifica
**in ordine si se opreste la prima potrivire**: daca esti proprietarul, se aplica
doar bitii proprietarului, chiar daca grupul ar avea mai mult.

### Bitii speciali (a patra cifra octala)

| Bit | Octal | Pe fisier executabil | Pe folder |
|---|---|---|---|
| SUID | 4000 | ruleaza cu drepturile **proprietarului**, nu ale celui care il porneste | - |
| SGID | 2000 | ruleaza cu grupul fisierului | fisierele noi **mostenesc grupul folderului** |
| sticky | 1000 | - | stergi doar **ce e al tau** (asa merge `/tmp`) |

```bash
ls -l /usr/bin/passwd      # -rwsr-xr-x root  -> s in loc de x: SUID
ls -ld /tmp                # drwxrwxrwt       -> t la sfarsit: sticky
chmod 2770 /srv/proiect    # rwxrws---        -> s la grup: setgid
```

**SUID** e motivul pentru care poti sa-ti schimbi parola: `passwd` e al lui root
si are SUID, deci poate scrie in `/etc/shadow` cand il rulezi tu. E si motivul
pentru care fiecare program SUID e o tinta: un bug in el inseamna root. Un audit
incepe cu `find / -perm -4000 -type f 2>/dev/null` si cu intrebarea "ce cauta
asta aici?".

### Folderul de echipa, facut corect

Problema: ana creeaza un fisier in `/srv/proiect`. Grupul fisierului e `ana`
(grupul ei primar), deci dan nu-l poate modifica. Rezolvarea nu e `chmod 777`:

```bash
sudo groupadd proiect; sudo usermod -aG proiect ana; sudo usermod -aG proiect dan
sudo mkdir /srv/proiect
sudo chown root:proiect /srv/proiect
sudo chmod 2770 /srv/proiect    # 2 = setgid: tot ce se creeaza aici primeste grupul proiect
```

### umask

Permisiunile cu care se nasc fisierele = maximul (666 fisiere, 777 foldere) din
care se **scad** bitii din umask.

| umask | fisiere | foldere | cand |
|---|---|---|---|
| 022 | 644 | 755 | implicit: toti pot citi |
| 027 | 640 | 750 | servere: altii nu vad nimic |
| 077 | 600 | 700 | secrete: doar proprietarul |
| 002 | 664 | 775 | foldere de echipa: grupul poate scrie |

### ACL: cand trei categorii nu ajung

"Mara trebuie sa citeasca fisierul asta, dar nu e in grup si nu vreau sa-l vada
toti." Modelul clasic nu poate. ACL (Access Control List) poate:

```bash
setfacl -m u:mara:r raport.txt      # mara: doar citire
setfacl -m g:piloti:rw raport.txt   # grupul piloti: citire si scriere
getfacl raport.txt                  # vezi lista
setfacl -x u:mara raport.txt        # scoate intrarea
setfacl -b raport.txt               # sterge tot ACL-ul
setfacl -d -m g:proiect:rwx dir/    # ACL implicit: mostenit de tot ce se creeaza in dir
```

Un `+` la sfarsitul permisiunilor in `ls -l` (`-rw-r-----+`) inseamna ca exista
ACL. Atentie: cu ACL, bitii de grup din `ls -l` arata **masca** (plafonul pentru
toate intrarile numite), nu drepturile grupului.

ACL-urile sunt usor de uitat si greu de auditat. Regula: intai grupuri; ACL
doar pentru exceptii, si noteaza undeva de ce.

## Fa, nu citi

```bash
cd ~/users-lessons/06-acces-fisiere
bash demo/echipa.sh                  # folder de echipa fara si cu setgid
bash demo/sticky.sh                  # cine poate sterge fisierul cui
bash demo/acl.sh                     # o exceptie pentru un singur om
ls -l /usr/bin/passwd /usr/bin/sudo /usr/bin/su
find / -perm -4000 -type f 2>/dev/null          # toate programele SUID
find / -perm -2000 -type f 2>/dev/null | head   # si SGID
find / -xdev -type d -perm -0002 ! -perm -1000 2>/dev/null | head   # foldere scriibile de toti, fara sticky
umask; (umask 077; touch /tmp/secret; ls -l /tmp/secret); rm /tmp/secret
```

Intrebari:
- De ce nu merge SUID pe scripturi bash? (Kernelul il ignora intentionat. Ce
  s-ar putea intampla intre momentul in care kernelul citeste `#!/bin/bash` si
  momentul in care bash deschide fisierul?)
- In `demo/echipa.sh`, de ce nu poate dan modifica fisierul anei in folderul fara setgid?
- De ce e `/tmp` 1777 si nu 777?

## Sarcini (verificate de ./test.sh)

1. `partajat.sh DIR GRUP` - creeaza DIR ca folder de echipa: proprietar root,
   grup GRUP, permisiuni 2770. Membrii creeaza fisiere care primesc automat
   grupul GRUP; cine nu e in grup nu poate nici macar lista.
2. `acl.sh FISIER USER` - da lui USER drept de **citire** pe FISIER printr-un
   ACL, fara sa schimbi proprietarul, grupul sau drepturile pentru "altii".
3. `suid.sh DIR` - afiseaza, sortat, caile fisierelor de sub DIR care au bitul
   SUID (indiciu: `find -perm -4000`; cratima inseamna "cel putin acesti biti").
4. `umask_sigur.sh DIR` - creeaza `DIR/privat.txt` si folderul `DIR/d` astfel
   incat sa aiba 640, respectiv 750, **fara** `chmod`: doar setand umask in script.

Verifica: `./test.sh`.
