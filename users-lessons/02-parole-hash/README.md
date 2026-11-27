# 02 - Parole si hash-uri: /etc/shadow, MD5 si de ce nu "criptam" parole

Scop: sa citesti `/etc/shadow`, sa recunosti algoritmul dupa prefix, sa intelegi
de ce MD5 e interzis pentru parole si sa setezi o politica de expirare. 60 de minute.

## Concept

### Hash nu inseamna criptare

| | Criptare | Hash |
|---|---|---|
| Directie | dus-intors (cu cheia decriptezi) | doar dus, nu exista "dehash" |
| Exemple | AES, RSA | MD5, SHA-256, yescrypt |
| Pentru | date pe care trebuie sa le citesti iar | verificare: parole, integritate |

Lumea zice "parola e criptata cu MD5". E gresit de doua ori: MD5 e hash, nu
criptare, si nu mai e acceptabil pentru parole. Sistemul **nu stie** parola ta.
La login calculeaza hash-ul a ce ai tastat si il compara cu cel salvat.

### /etc/shadow

Citibil doar de root. 9 campuri:

```
ana:$y$j9T$tO5M...$pQzZ...:20050:1:90:14:::
 |          |         |    |  |  |
 |          |         |    |  |  cu cate zile inainte esti avertizat
 |          |         |    |  varsta maxima a parolei (zile)
 |          |         |    varsta minima (zile intre doua schimbari)
 |          |         ultima schimbare (zile de la 1 ian 1970; 0 = schimba la primul login)
 |          hash-ul, in format $id$sare$hash
 login
```

Campurile 7-8: zile de gratie dupa expirare si data la care expira **contul**.

Prefixul spune algoritmul:

| Prefix | Algoritm | Verdict |
|---|---|---|
| `$1$` | MD5-crypt | **interzis**: milioane-miliarde de incercari pe secunda pe o placa video |
| `$5$` | SHA-256-crypt | acceptabil, vechi |
| `$6$` | SHA-512-crypt | bun, implicit pe multe distributii |
| `$2b$` | bcrypt | bun |
| `$y$` | yescrypt | implicit pe Ubuntu/Debian/Fedora noi; cere si memorie, nu doar CPU |
| `!` sau `*` in fata | cont blocat / fara parola valida | nu se poate loga cu parola |
| gol | **fara parola** | oricine intra. Alarma. |

### Sarea si viteza

**Sarea** (salt) e un sir aleator diferit pentru fiecare cont, amestecat in
hash. Doi oameni cu aceeasi parola au hash-uri diferite, deci atacatorul nu
poate folosi un tabel precalculat si trebuie sa atace fiecare cont separat.

Un hash bun de parole e **intentionat lent**. Tie nu-ti pasa de 50 ms la login.
Atacatorului ii pasa: 50 ms x 10 miliarde de incercari = 16 ani. MD5 a fost
facut sa fie rapid (pentru sume de control), exact opusul a ce vrei aici.

MD5 ca suma de control (`md5sum fisier`) detecteaza coruperi accidentale, dar
se pot fabrica doua fisiere diferite cu acelasi MD5. Pentru integritate
foloseste `sha256sum`.

### Comenzi

```bash
sudo getent shadow ana              # linia din shadow
sudo passwd -S ana                  # stare: P = are parola, L = blocat, NP = fara parola
sudo passwd ana                     # seteaza parola (interactiv)
echo 'ana:ParolaNoua' | sudo chpasswd      # neinteractiv, pentru scripturi
sudo passwd -l ana; sudo passwd -u ana     # blocheaza / deblocheaza
sudo passwd -e ana                  # expira parola: o schimba la urmatorul login
sudo chage -l ana                   # politica de expirare, citibila
sudo chage -M 90 -m 1 -W 14 ana     # max 90 zile, min 1, avertizare cu 14 zile inainte
openssl passwd -6 -salt SARE parola # calculeaza un hash SHA-512-crypt
mkpasswd -m yescrypt                # la fel, pentru yescrypt
```

Politica implicita pentru conturile noi e in `/etc/login.defs` (`PASS_MAX_DAYS`,
`ENCRYPT_METHOD`); regulile de complexitate sunt in PAM (lectia 05).

## Fa, nu citi

```bash
cd ~/users-lessons/02-parole-hash
bash demo/anatomie.sh               # un cont real, shadow camp cu camp
bash demo/sare.sh                   # aceeasi parola, sari diferite
bash demo/viteza.sh                 # MD5 vs yescrypt, cronometrat
sudo cat /etc/shadow | cut -c1-40
ls -l /etc/passwd /etc/shadow       # cine le poate citi?
cat date/shadow | cut -d: -f1,2 | cut -c1-30
echo test > /tmp/f; md5sum /tmp/f; sha256sum /tmp/f
```

Intrebari:
- `/etc/passwd` e citibil de toti, `/etc/shadow` doar de root. De ce au fost
  despartite? (indiciu: ce poate face cineva care are hash-urile?)
- `demo/viteza.sh` arata de cate ori e yescrypt mai lent. Cine pierde din asta?
- De ce o parola lunga si simpla ("patru-cuvinte-la-intamplare") bate una scurta si complicata?
- Daca gasesti `$1$` in shadow pe un server, ce faci? (indiciu: hash-ul se
  recalculeaza abia cand omul isi schimba parola: `passwd -e`)

## Sarcini (verificate de ./test.sh)

`date/shadow` e un fisier **fals**, generat pentru exercitiu; conturile nu exista nicaieri.

1. `algoritmi.sh SHADOW` - pentru fiecare cont, sortat dupa nume, o linie
   `nume: ALG` unde ALG e `md5`, `sha256`, `sha512`, `bcrypt`, `yescrypt`,
   `blocat` (campul incepe cu `!` sau `*`) sau `fara-parola` (camp gol).
2. `slabe.sh SHADOW` - afiseaza, sortat, conturile care trebuie reparate azi:
   cele cu MD5 si cele fara parola.
3. `hash.sh PAROLA SARE` - afiseaza hash-ul SHA-512-crypt al parolei cu sarea
   data (indiciu: `openssl passwd -6`). Ruleaza-l de doua ori cu aceeasi sare,
   apoi cu alta.
4. `sparge.sh SHADOW USER LISTA` - arata de ce MD5 + parola slaba = cont pierdut.
   Ia hash-ul `$1$sare$...` al lui USER, si pentru fiecare cuvant din LISTA
   calculeaza `openssl passwd -1 -salt SARE cuvant`. Daca se potriveste, afiseaza
   `parola: CUVANT` (cod 0). Daca nu gaseste: `negasit` (cod 1). Daca hash-ul
   nu e MD5: mesaj pe stderr si cod 2.
5. `politica.sh USER` - seteaza pentru contul USER (real, in container): varsta
   maxima 90 de zile, minima 1, avertizare 14.

`sparge.sh` e un exercitiu pe date false. Pe conturi reale, fara acordul scris
al proprietarului sistemului, e infractiune (Codul penal, art. 360: acces ilegal
la un sistem informatic).

Verifica: `./test.sh`.
