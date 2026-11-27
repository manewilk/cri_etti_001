# 00 - Identitate: cine esti pentru Linux

Scop: sa intelegi ca pentru kernel un utilizator e doar un numar (UID), si sa
citesti fluent `/etc/passwd` si `/etc/group`. 30 de minute.

## Concept

Kernelul nu stie de "ana". Stie de **UID 1000**. Numele e doar o traducere
facuta de fisierele de mai jos. Fiecare proces si fiecare fisier poarta un UID
si un GID, iar toate deciziile de acces se iau comparand aceste numere.

**`/etc/passwd`** - un cont pe linie, 7 campuri separate prin `:`

```
ana:x:1000:1000:Ana Pop,pilot:/home/ana:/bin/bash
 |  |   |    |        |          |         |
 |  |   |    |        |          |         shell-ul de login
 |  |   |    |        |          folderul home
 |  |   |    |        comentariu (GECOS): nume real, rol
 |  |   |    GID-ul grupului primar
 |  |   UID
 |  x = parola e in /etc/shadow (lectia 02)
 nume de login
```

**`/etc/group`** - 4 campuri: `piloti:x:2000:ana,mara` = nume, parola (nefolosita),
GID, membri suplimentari.

Un utilizator are **un grup primar** (campul 4 din passwd; fisierele noi il
primesc) si **oricate grupuri suplimentare** (apare in lista de membri din group).

| UID | Cine | Observatii |
|---|---|---|
| 0 | root | Kernelul nu verifica permisiuni pentru UID 0. Numele nu conteaza, numarul da. |
| 1-999 | conturi de sistem | servicii (www-data, sshd). De obicei shell `/usr/sbin/nologin`. |
| 1000+ | oameni | primul om creat e 1000 |
| 65534 | nobody | "nimeni", pentru procese fara niciun drept |

Comenzi:

```bash
whoami; id                      # cine sunt, cu UID, GID si toate grupurile
id ana; groups ana              # la fel pentru altcineva
getent passwd ana               # linia din passwd (merge si cu LDAP, nu doar fisierul)
getent group sudo               # cine e in grupul sudo
cut -d: -f1,3,7 /etc/passwd     # nume, UID, shell pentru toate conturile
```

De ce `getent` si nu `grep` in fisier: in firme conturile vin dintr-un director
central (LDAP, Active Directory, SSSD). `getent` intreaba toate sursele din
`/etc/nsswitch.conf`; `grep /etc/passwd` vede doar conturile locale.

## Fa, nu citi

```bash
cd ~/users-lessons/00-identitate
id; id root; id nobody
bash demo/campuri.sh ubuntu          # linia ta din passwd, camp cu camp
bash demo/campuri.sh www-data
bash demo/conturi.sh                 # toate conturile, impartite pe categorii
grep -c . /etc/passwd; grep -c nologin /etc/passwd
getent group sudo adm
cat /etc/nsswitch.conf | grep -E '^(passwd|group|shadow)'
ls -ln ~ | head -5; ls -l ~ | head -5     # -n arata numerele, nu numele
```

Intrebari:
- Cate conturi din container sunt oameni si cate sunt servicii? De ce exista
  conturi de serviciu deloc (indiciu: ce s-ar intampla daca serverul web ar rula ca root)?
- In `date/passwd` exista un cont `toor` cu UID 0. De ce e asta o alarma de securitate?
- Ce inseamna shell-ul `/usr/sbin/nologin`? Incearca `sudo -iu www-data`.

## Sarcini (verificate de ./test.sh)

Scripturile lucreaza pe fisierele din `date/` (copii false de passwd si group),
ca rezultatul sa fie acelasi oriunde.

1. `oameni.sh PASSWD` - afiseaza, sortat, numele conturilor de **oameni care se
   pot loga**: UID intre 1000 si 65533 si shell care nu se termina in `nologin`
   sau `false`. Indiciu: `awk -F:` cu conditii pe `$3` si `$7`.
2. `grupurile_lui.sh USER PASSWD GROUP` - afiseaza, sortat, toate grupurile lui
   USER: cel primar (dupa GID-ul din passwd) si cele suplimentare. Daca USER nu
   exista in PASSWD: mesaj pe stderr si cod de iesire 1.
3. `uid0.sh PASSWD` - afiseaza, sortat, toate conturile cu UID 0. Pe un sistem
   sanatos apare doar `root`. E primul lucru pe care il verifica un audit.
4. `eu.sh` - afiseaza pentru utilizatorul curent o linie
   `user=NUME uid=N gid=N grupuri=K`, unde K e numarul de grupuri (indiciu: `id -G | wc -w`).

Verifica: `./test.sh`. Solutiile sunt in `solutii/`, uita-te dupa ce incerci.
