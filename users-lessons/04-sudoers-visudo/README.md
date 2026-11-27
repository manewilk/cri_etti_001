# 04 - sudoers si visudo

Scop: sa citesti si sa scrii reguli sudo, sa nu editezi niciodata sudoers fara
`visudo`, si sa recunosti regulile care par restrictive dar dau root. 60 de minute.
**Doar in container.**

## Concept

### De ce visudo

`/etc/sudoers` cu o greseala de sintaxa = **sudo nu mai merge pentru nimeni**.
Daca root nu are parola (cazul normal), tocmai te-ai incuiat pe dinafara.

`visudo` deschide o copie, o **verifica** la salvare si o instaleaza doar daca e
valida. Tine si un lacat, ca doi admini sa nu editeze simultan.

```bash
sudo visudo                          # editeaza /etc/sudoers
sudo visudo -f /etc/sudoers.d/piloti # editeaza un fragment
visudo -cf fisier                    # doar verifica (-c) un fisier (-f), fara sa instaleze
sudo visudo -c                       # verifica toata configuratia activa
EDITOR=nano sudo visudo              # alt editor decat cel implicit
```

### Anatomia unei reguli

```
ana     ALL=(ALL:ALL) NOPASSWD: /usr/bin/systemctl restart telemetrie
 |       |    |   |       |         |
 |       |    |   |       |         comanda, CU CALE ABSOLUTA si eventual argumente
 |       |    |   |       fara parola (optional; implicit cere parola TA)
 |       |    |   ca ce grup
 |       |    ca ce utilizator are voie sa ruleze (root, daca lipseste)
 |       pe ce masina (ALL; conteaza cand acelasi fisier e distribuit pe multe servere)
 cine: utilizator, sau %grup
```

```
%sudo     ALL=(ALL:ALL) ALL                       # membrii grupului sudo: orice, cu parola
%mecanici ALL=(root) NOPASSWD: /usr/bin/systemctl restart telemetrie, /usr/bin/journalctl -u telemetrie
dan       ALL=(www-data) /usr/bin/php             # dan poate rula php ca www-data, nu ca root

Cmnd_Alias CONTURI = /usr/sbin/useradd, /usr/sbin/usermod, /usr/sbin/userdel
User_Alias HELPDESK = mara, ion
HELPDESK  ALL=(root) CONTURI

Defaults  secure_path="/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin"
Defaults  logfile="/var/log/sudo.log"
```

Reguli de citire:
- daca se potrivesc mai multe reguli, castiga **ultima**;
- `ALL` la comenzi inseamna root complet. `NOPASSWD: ALL` inseamna root complet
  pentru oricine se aseaza la tastatura ta;
- da drepturi **grupurilor**, nu oamenilor. Omul vine si pleaca din grup (lectia 07).

### /etc/sudoers.d/

Nu modifica `/etc/sudoers`. Pune un fisier per rol in `/etc/sudoers.d/`:

- numele **fara punct si fara `~`** (`piloti`, nu `piloti.conf`): sudo le ignora pe celelalte, in tacere;
- proprietar root, permisiuni **0440**;
- verificat cu `visudo -cf` **inainte** sa ajunga acolo.

Reteta sigura, de folosit in orice script:

```bash
tmp=$(mktemp)
echo '%piloti ALL=(root) NOPASSWD: /usr/bin/du' > "$tmp"
visudo -cf "$tmp" && sudo install -o root -g root -m 0440 "$tmp" /etc/sudoers.d/piloti
rm -f "$tmp"
```

### Reguli care par sigure si nu sunt

Orice program care poate porni alt program sau scrie fisiere arbitrare, rulat
ca root, **este** root:

| Regula | Evadarea |
|---|---|
| `/usr/bin/vim /etc/hosts` | in vim: `:!bash` |
| `/usr/bin/less /var/log/syslog` | in less: `!bash` |
| `/usr/bin/find` | `sudo find . -exec bash \;` |
| `/usr/bin/awk`, `python3`, `perl` | `sudo awk 'BEGIN{system("bash")}'` |
| `/usr/bin/tar`, `rsync`, `cp` | suprascrii `/etc/sudoers` sau `/etc/shadow` |
| `/usr/bin/systemctl *` | wildcard-ul acopera mai mult decat credeai |
| comanda fara cale absoluta, sau script pe care userul il poate modifica | inlocuieste scriptul |

Lista completa: cauta "GTFOBins". Regulile bune dau comenzi **exacte, cu
argumente**, pe programe care nu au "iesire in shell". Pentru editat fisiere:
`sudoedit`, nu `vim`.

## Fa, nu citi

```bash
cd ~/users-lessons/04-sudoers-visudo
sudo cat /etc/sudoers | grep -v '^#' | grep -v '^$'
sudo ls -l /etc/sudoers.d/; sudo cat /etc/sudoers.d/ubuntu
sudo -l                              # regulile tale, rezolvate
visudo -cf date/bun.sudoers; visudo -cf date/stricat.sudoers
bash demo/stricat.sh                 # ce prinde visudo si ce s-ar fi intamplat fara el
bash demo/rol.sh                     # un grup primeste dreptul la O comanda
bash demo/evadare.sh                 # de ce "doar find" inseamna root
sudo visudo -c
```

Intrebari:
- In `date/audit.sudoers`, care reguli dau root complet, direct sau prin evadare? (Sunt 7 din 8.)
- De ce verifica `sudo` permisiunile 0440 si proprietarul fisierelor din sudoers.d?
- Ai stricat sudoers pe un server si root nu are parola. Ce optiuni mai ai?
  (indicii: o sesiune de root ramasa deschisa, `pkexec`, consola de recuperare)
  De asta: **tine un shell de root deschis** cat timp modifici sudoers sau PAM.

## Sarcini (verificate de ./test.sh)

1. `valideaza.sh FISIER` - afiseaza `valid` (cod 0) sau `invalid` (cod 1),
   folosind `visudo -cf`. Nimic altceva pe ecran.
2. `periculos.sh FISIER` - audit: afiseaza, sortat cu `LC_ALL=C sort`, primul
   camp (cine) al regulilor care dau `NOPASSWD:` pe `ALL`. Ignora comentariile
   si accepta si forma fara spatiu, `NOPASSWD:ALL`.
3. `rol.sh GRUP COMANDA...` - instaleaza `/etc/sudoers.d/rol-GRUP` care da
   grupului GRUP dreptul de a rula comenzile date, ca root, fara parola.
   Fiecare argument e o comanda. Cerinte:
   - orice comanda fara cale absoluta (nu incepe cu `/`): mesaj pe stderr,
     cod 1, **nimic instalat**;
   - fragmentul e verificat cu `visudo -cf` inainte de instalare;
   - fisierul final: proprietar root, permisiuni 440.

Verifica: `./test.sh`.
