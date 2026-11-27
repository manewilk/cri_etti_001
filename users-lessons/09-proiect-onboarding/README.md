# 09 - Proiect: onboarding, offboarding si audit

Scop: sa legi tot ce ai invatat in cele trei scripturi pe care le are orice
echipa de administrare: **vine un om**, **pleaca un om**, **cine are acces acum**.
2 ore. **Doar in container.**

## Povestea

Clubul de drone are un server. Pana acum conturile s-au facut de mana si nimeni
nu mai stie cine are ce. Primesti lista echipei (`date/echipa.csv`) si trebuie
sa automatizezi ciclul Joiner / Leaver, plus un raport de audit.

```
user,nume,rol
ana,Ana Pop,pilot
dan,Dan Ionescu,mecanic
```

Rol = grup Linux (lectia 07). Ce are voie fiecare rol se defineste separat, o
singura data, in sudoers (lectia 04) si in permisiunile folderelor (lectia 06);
scripturile de aici se ocupa doar de **cine e in ce rol**.

## Inainte sa scrii cod

Ruleaza de mana, pentru un singur om, fiecare pas. Abia apoi pune-l in script.

```bash
cd ~/users-lessons/09-proiect-onboarding
cat date/echipa.csv
sudo groupadd pilot
sudo useradd -m -s /bin/bash -c "Ana Pop" -G pilot ana
sudo chmod 750 /home/ana
sudo chage -M 90 -d 0 ana; sudo chage -l ana
sudo passwd -S ana; id ana
sudo userdel -r ana; sudo groupdel pilot       # curata, apoi automatizeaza
```

## Sarcini (verificate de ./test.sh)

### 1. `onboard.sh FISIER_CSV`

Pentru fiecare linie din CSV (sari peste antet, linii goale si linii care incep cu `#`):

- creeaza grupul rolului, daca lipseste;
- daca userul **nu exista**: creeaza-l cu home, shell `/bin/bash`, numele
  complet in comentariu, rolul ca grup suplimentar; home-ul cu permisiuni 750;
  parola expira la 90 de zile si trebuie schimbata la primul login
  (`chage -M 90 -d 0`). Afiseaza `creat: USER (ROL)`;
- daca userul **exista**: doar adauga-l in grupul rolului, fara sa-i strici
  celelalte grupuri. Afiseaza `exista: USER (ROL)`.

Scriptul nu seteaza parole. Contul nou e blocat pana cand adminul ii da omului
o parola temporara pe un canal separat (sau, mai bine, ii instaleaza cheia SSH, lectia 08).

Capcane:
- `sudo` in interiorul unui `while read` poate inghiti restul fisierului de pe
  stdin. Citeste CSV-ul pe alt descriptor: `while IFS=, read -r u n r <&3; do ... done 3< "$csv"`.
- Ultima linie fara newline la sfarsit: `read` intoarce fals, dar variabilele
  sunt pline. Tiparul sigur: `while read ... || [[ -n $u ]]`.
- Fisier salvat pe Windows: fiecare linie se termina in `\r`, iar grupul ajunge
  sa se numeasca `pilot\r`. Curata cu `${r%$'\r'}`.

### 2. `offboard.sh USER FOLDER_ARHIVA`

Cand pleaca cineva, contul **nu se sterge** in prima zi: fisierele raman cu un
proprietar cunoscut, jurnalele raman lizibile, iar UID-ul nu e refolosit din
greseala. Se dezactiveaza:

- arhiveaza home-ul in `FOLDER_ARHIVA/USER.tar.gz` (permisiuni 600, al lui root);
- blocheaza parola (`usermod -L`);
- expira contul (`usermod -e 1`: data de expirare in trecut, deci nici cheia SSH nu mai merge);
- shell `/usr/sbin/nologin`;
- scoate-l din **toate** grupurile suplimentare (`usermod -G ""`);
- afiseaza `dezactivat: USER`.

Daca USER nu exista: mesaj pe stderr, cod 1.

Pe un sistem real mai urmeaza: oprirea proceselor lui (`pkill -u`), stergerea
`authorized_keys`, a joburilor cron (`crontab -r -u`), revocarea tokenurilor
din alte sisteme, si stergerea definitiva a contului dupa perioada de retentie.

### 3. `audit.sh`

Raportul pentru revizuirea de acces. Pentru fiecare om (UID 1000-65533), sortat
dupa nume, o linie:

```
USER:GRUPURI:STARE
```

- GRUPURI: grupurile lui, sortate, separate prin virgula, **fara** grupul
  personal (cel cu acelasi nume ca userul). Poate fi gol.
- STARE: `activ` daca are parola utilizabila (`passwd -S` arata `P`), altfel `blocat`.

Exemplu: `ana:pilot,sudo:activ`, `fost::blocat`.

Indicii: `id -nG`, `tr`, `grep -vx`, `paste -sd,`, `sudo passwd -S USER | awk '{print $2}'`.

## Dupa ce trece testul

Incearca pe echipa din `date/echipa.csv` si uita-te la rezultat:

```bash
bash onboard.sh date/echipa.csv; bash audit.sh
bash onboard.sh date/echipa.csv            # a doua oara: totul "exista", nicio eroare
echo 'ana:Zbor-Liber-2026' | sudo chpasswd; bash audit.sh
bash offboard.sh dan /srv/arhiva; bash audit.sh; sudo tar tzf /srv/arhiva/dan.tar.gz
```

Idei de extins (fara test, pentru tine):
- `onboard.sh` instaleaza si o cheie SSH publica dintr-o a patra coloana;
- `audit.sh --sudo` listeaza cine poate deveni root si cum (grupul `sudo` + `/etc/sudoers.d/`);
- un `mover.sh USER ROL_VECHI ROL_NOU` care adauga si scoate in aceeasi operatie;
- raportul comparat cu cel de ieri (`diff`), trimis pe mail doar daca s-a schimbat ceva.

Verifica: `./test.sh`.
