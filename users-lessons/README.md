# Utilizatori, drepturi si securitate in Linux

10 lectii despre cine are voie sa faca ce pe un sistem Linux: conturi, parole,
`su` si `sudo`, sudoers, PAM, permisiuni, roluri (RBAC), chei SSH, audit.
Sunt complementare cu `../bash-lessons` si construite la fel:

- `README.md` - conceptul, apoi "Fa, nu citi": comenzi de rulat si de stricat;
- `demo/` - scripturi care arata pe viu ce se intampla (creeaza conturi de test si le sterg la final);
- `date/` - fisiere de exercitiu (copii **false** de passwd, shadow, sudoers, jurnale);
- **sarcini** verificate automat de `./test.sh`;
- `solutii/` - solutii de referinta. Dupa ce ai incercat.

De ce conteaza: la primul job nu primesti root. Primesti un cont, cateva
grupuri si un rol, iar in prima saptamana auzi "IAM", "RBAC", "least privilege",
"MFA", "access review". Toate sunt aceleasi idei pe care le exersezi aici cu
`useradd`, grupuri si sudoers, doar la alta scara.

## Unde lucrezi: doar in container

```bash
cd etti-an1
docker compose build          # o data, dupa ce ai luat aceste lectii (adauga sshd, pamtester)
docker compose run --rm shell
cd ~/users-lessons/00-identitate
cat README.md
```

**Nu rula demo-urile si testele pe laptopul tau sau pe un server real.** Ele
creeaza si sterg conturi, scriu in `/etc/sudoers.d/` si modifica `/etc/pam.d/su`.
In container nu conteaza: `--rm` il arunca la iesire si la urmatoarea pornire
e iar curat. De aceea scripturile care modifica sistemul verifica intai ca sunt
in container si refuza altfel (`lib/laborator.sh`).

Conturile de test au prefixe (`demo_`, `t01_` ... `t09_`), ca sa nu se
calce cu nimic real. Daca un test e intrerupt la mijloc si lasa resturi, iesi
din container si porneste-l din nou.

Cerinte: lectiile 00-05 din `bash-lessons` (variabile, `if`, bucle, functii,
redirectare) si, pentru sarcinile cu text, lectia 07 (`grep`, `sed`, `awk`).

## Cum lucrezi

1. Citeste conceptul.
2. Ruleaza tot ce e la "Fa, nu citi". Citeste demo-urile inainte sa le rulezi: sunt scurte.
3. Raspunde la intrebari in `notite.md` (fisierul nu intra in git).
4. Scrie scripturile de la "Sarcini" **in folderul lectiei**.
5. `./test.sh` pana trece tot. `./test_all.sh` din acest folder arata progresul general.
6. Compara cu `solutii/`.

## Lectiile

| # | Lectia | Ce inveti | Timp |
|---|---|---|---|
| 00 | [Identitate](00-identitate/) | UID/GID, `/etc/passwd`, `/etc/group`, `id`, `getent`, conturi de sistem | 30 min |
| 01 | [Conturi](01-conturi/) | `useradd`, `usermod -aG` (si capcana fara `-a`), `userdel`, conturi de serviciu | 45 min |
| 02 | [Parole si hash-uri](02-parole-hash/) | `/etc/shadow`, hash vs criptare, sare, de ce MD5 e interzis, yescrypt, `chage` | 60 min |
| 03 | [su vs sudo](03-su-sudo/) | a cui parola, `su -`, `sudo -i/-u/-l`, capcana cu `>`, `SUDO_USER`, `EUID` | 45 min |
| 04 | [sudoers si visudo](04-sudoers-visudo/) | sintaxa regulilor, `/etc/sudoers.d/`, `visudo -cf`, reguli care par sigure si dau root | 60 min |
| 05 | [PAM](05-pam/) | stiva de module, `auth/account/password/session`, `required` vs `sufficient`, `pam_wheel`, `pam_limits`, `pam_pwquality` | 60 min |
| 06 | [Acces la fisiere](06-acces-fisiere/) | folder de echipa cu setgid, sticky, SUID, ACL (`setfacl`), umask | 60 min |
| 07 | [RBAC](07-rbac/) | utilizator -> rol -> permisiune; Linux vs AWS IAM vs Kubernetes; privilegiu minim, separarea atributiilor | 60 min |
| 08 | [SSH si jurnale](08-ssh-audit/) | chei ed25519, `authorized_keys`, intarirea `sshd_config`, citirea `auth.log` | 60 min |
| 09 | [Proiect](09-proiect-onboarding/) | `onboard.sh`, `offboard.sh`, `audit.sh`: ciclul Joiner / Leaver si revizuirea de acces | 2 h |

## Reguli de aur

1. **`visudo`**, niciodata un editor direct pe sudoers. `visudo -cf fisier` inainte de orice instalare.
2. **Tine un shell de root deschis** cat modifici sudoers, PAM sau sshd, si testeaza din alt terminal.
3. **`usermod -aG`**, niciodata `-G` singur.
4. Drepturi pentru **grupuri**, nu pentru oameni. Omul intra si iese din grup.
5. **Privilegiu minim**: comanda exacta, nu `ALL`. `NOPASSWD: ALL` exista doar in laborator.
6. **Parolele se hash-uiesc, nu se cripteaza**, cu un algoritm lent si cu sare. MD5 nu.
7. **Cheia privata nu pleaca de pe dispozitivul tau.** Nici la admin, nici pe chat, nici in git.
8. Contul celui plecat se **dezactiveaza in aceeasi zi**; se sterge mai tarziu.
9. Fara conturi comune. Daca doi oameni stiu aceeasi parola, jurnalul nu mai are valoare.
10. Exersezi atacuri doar pe sistemele tale sau cu acord scris.

## Mic dictionar pentru prima saptamana la job

| Termen | Pe scurt | Lectia |
|---|---|---|
| IAM | Identity and Access Management: cine esti si ce ai voie | 07 |
| AuthN / AuthZ | autentificare (dovedesti cine esti) / autorizare (ce ai voie) | 07 |
| RBAC | drepturi date rolurilor, nu oamenilor | 07 |
| Least privilege | exact cat iti trebuie, nu mai mult | 04, 07 |
| SoD | separation of duties: cine face nu si aproba | 07 |
| MFA / 2FA | al doilea factor pe langa parola | 05 |
| SSO | o singura autentificare pentru toate aplicatiile (in spate: LDAP, SAML, OIDC) | 00, 05 |
| Service account | cont pentru un program, nu pentru un om | 01 |
| JML | joiner / mover / leaver: ciclul de viata al accesului | 07, 09 |
| Access review | verificarea periodica a listei "cine are ce" | 09 |
| Privilege escalation | obtinerea de drepturi mai mari decat ti s-au dat | 04, 06 |
| Break-glass | cont de urgenta, sigilat si monitorizat | 07 |
| Hardening | inchiderea a tot ce nu e necesar | 08 |
| Audit trail | urma lasata de fiecare actiune privilegiata | 03, 08 |

## Mai departe

- `man sudoers`, `man pam.conf`, `man sshd_config`, `man 5 shadow`, `man 5 acl`: lungi, dar sunt sursa.
- LPIC-1 (102): subiectele 107.1 (conturi), 110.1-110.3 (securitate). LPIC-2: 210 (PAM, LDAP).
- Urmatorul pas natural: un director central (LDAP / FreeIPA) in loc de `/etc/passwd`, apoi un cont gratuit de AWS si primele politici IAM.
