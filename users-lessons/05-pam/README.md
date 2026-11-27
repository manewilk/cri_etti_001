# 05 - PAM: cine decide, de fapt, ca ai voie sa intri

Scop: sa citesti un fisier din `/etc/pam.d/`, sa stii cele 4 tipuri de module si
cuvintele de control, si sa faci doua modificari reale fara sa te incui pe
dinafara. 60 de minute. **Doar in container.**

## Concept

`login`, `sshd`, `su`, `sudo`, `passwd` au toate nevoie sa verifice cine esti.
In loc ca fiecare sa-si scrie propria verificare, toate intreaba **PAM**
(Pluggable Authentication Modules). PAM citeste `/etc/pam.d/NUME_SERVICIU` si
ruleaza, in ordine, o **stiva** de module.

Consecinta practica: vrei parole mai lungi, blocare dupa 5 incercari, cod de
pe telefon (MFA), conturi din Active Directory? Nu atingi `sshd` sau `sudo`.
Adaugi un modul in stiva.

### O linie

```
auth       required     pam_faillock.so  preauth deny=5 unlock_time=600
 |           |              |                |
 tip       control        modul            argumentele modulului
```

**Cele 4 tipuri** (4 intrebari diferite):

| Tip | Intrebarea | Exemple |
|---|---|---|
| `auth` | Esti cine spui ca esti? | parola (`pam_unix`), blocare dupa esecuri (`pam_faillock`), MFA |
| `account` | Ai voie sa intri acum? | cont expirat, ora permisa (`pam_time`), `/etc/nologin` |
| `password` | Cum se schimba parola? | complexitate (`pam_pwquality`), istoric (`pam_pwhistory`) |
| `session` | Ce se pregateste la intrare/iesire? | limite (`pam_limits`), creare home (`pam_mkhomedir`), mediu (`pam_env`) |

**Cuvantul de control** (ce se intampla cu rezultatul modulului):

| Control | Daca modulul esueaza | Daca reuseste |
|---|---|---|
| `required` | stiva va esua, dar **continua** pana la capat (atacatorul nu afla unde a picat) | continua |
| `requisite` | esec **imediat** | continua |
| `sufficient` | ignorat, continua | succes **imediat** (daca nimic `required` n-a picat inainte) |
| `optional` | ignorat | ignorat (conteaza doar daca e singurul modul) |
| `[success=1 default=ignore]` | forma detaliata: "la succes sari peste 1 linie" | asa arata fisierele Ubuntu |
| `@include common-auth` | - | include alt fisier |

### Pe Ubuntu/Debian

Fiecare serviciu include patru fisiere comune: `common-auth`, `common-account`,
`common-password`, `common-session`. Ele sunt generate de `pam-auth-update`; nu
le edita de mana pe un sistem real, foloseste `sudo pam-auth-update`.

Module pe care le vei intalni:

| Modul | Ce face | Configurare |
|---|---|---|
| `pam_unix` | verifica parola in `/etc/shadow` | optiuni pe linie (`yescrypt`, `nullok`) |
| `pam_pwquality` | lungime si complexitate la schimbarea parolei | `/etc/security/pwquality.conf` |
| `pam_faillock` | blocheaza contul dupa N esecuri | `/etc/security/faillock.conf`, comanda `faillock` |
| `pam_wheel` | doar membrii unui grup pot folosi `su` | linie in `/etc/pam.d/su` |
| `pam_limits` | limite de resurse per utilizator | `/etc/security/limits.conf`, `limits.d/` |
| `pam_nologin` | daca exista `/etc/nologin`, intra doar root | - |
| `pam_mkhomedir` | creeaza home la primul login (conturi din LDAP) | - |
| `pam_sss`, `pam_ldap` | autentificare in director central | SSSD |
| `pam_google_authenticator`, `pam_u2f` | al doilea factor | - |
| `pam_deny` / `pam_permit` | refuza / accepta mereu | plasa de siguranta la capatul stivei |

**Regula de aur**: inainte sa modifici PAM pe un server real, deschide un al
doilea terminal ca root si **nu-l inchide** pana nu ai testat un login nou. O
greseala in `common-auth` blocheaza pe toata lumea, inclusiv `sudo`.

## Fa, nu citi

```bash
cd ~/users-lessons/05-pam
ls /etc/pam.d/; ls /usr/lib/*/security/ | head -30
cat /etc/pam.d/sudo; grep -v '^#' /etc/pam.d/common-auth | grep -v '^$'
grep -v '^#' /etc/pam.d/common-password | grep -v '^$'    # pam_pwquality sta inaintea lui pam_unix
bash demo/harta.sh sudo              # stiva lui sudo, cu @include desfacute
bash demo/harta.sh su
bash demo/wheel.sh                   # pam_wheel: su refuza pe cine nu e in grup, chiar cu parola buna
bash demo/limite.sh                  # pam_limits: limita de procese pentru un utilizator
man pam.conf; man pam_wheel; man pam_faillock
cat /etc/security/faillock.conf | grep -v '^# ' | head; cat /etc/security/limits.conf | tail -15
# daca ai reconstruit imaginea (pamtester e instalat):
pamtester -v sudo ubuntu acct_mgmt
```

Intrebari:
- In `common-auth`, urmareste `[success=1 default=ignore]` pe `pam_unix`: ce
  linie e sarita la succes, si ce se intampla la esec?
- De ce `required` nu opreste stiva la primul esec? Ce ar afla un atacator daca ar opri-o?
- In `demo/wheel.sh`, utilizatorul stie parola corecta si tot e refuzat. Ce tip
  de modul (`auth`/`account`) a decis, si de ce e asta un exemplu de "aparare in straturi"?

## Sarcini (verificate de ./test.sh)

Primele trei lucreaza pe **copii** ale fisierelor, primite ca argument: asa se
lucreaza si in realitate (modifici o copie, verifici, apoi instalezi).

1. `stiva.sh FISIER TIP` - afiseaza, in ordine, numele modulelor (`pam_X.so`)
   de tipul TIP din FISIER. Ignora comentariile si `@include`. Atentie la
   liniile cu `[success=1 default=ignore]`: modulul nu e mereu al treilea cuvant.
2. `su_wheel.sh FISIER` - in copia lui `/etc/pam.d/su` (vezi `date/su.pam`),
   activeaza linia `auth required pam_wheel.so` (cea simpla, fara `trust`, fara
   `deny`), stergand `#` din fata. Restul fisierului ramane neatins. Idempotent.
3. `calitate.sh FISIER` - intr-un fisier de tip `pwquality.conf`
   (vezi `date/pwquality.conf`) seteaza `minlen = 12` si `minclass = 3`.
   Daca cheia exista (chiar comentata), inlocuieste prima aparitie; daca nu
   exista, adaug-o la sfarsit. Rulat de doua ori, nu dubleaza liniile.
4. `limita.sh USER N` - limiteaza la N numarul de procese ale lui USER, cu o
   limita `hard nproc` scrisa in `/etc/security/limits.d/90-USER.conf`
   (format: `cine tip resursa valoare`). Testul verifica apoi `ulimit -Hu` intr-o sesiune a lui USER.

Verifica: `./test.sh`.
