# 08 - Chei SSH, intarirea sshd si jurnale

Scop: sa te autentifici cu cheie in loc de parola, sa inchizi cele doua usi
clasice din `sshd_config`, si sa citesti dintr-un jurnal cine a incercat sa
intre. 60 de minute.

## Concept

### Cheie in loc de parola

O pereche de chei: **privata** (ramane doar la tine, pe laptop) si **publica**
(o pui pe orice server). Serverul iti trimite o provocare pe care o poate
rezolva doar cine are cheia privata. Parola nu circula, deci nu poate fi
ghicita, nici furata de pe server.

```bash
ssh-keygen -t ed25519 -C "ana@laptop"     # genereaza ~/.ssh/id_ed25519 si id_ed25519.pub
ssh-copy-id ana@server                    # adauga cheia publica in ~/.ssh/authorized_keys de pe server
ssh ana@server                            # intri fara parola contului
ssh-keygen -lf ~/.ssh/id_ed25519.pub      # amprenta cheii (o compari, nu cheia intreaga)
ssh-add ~/.ssh/id_ed25519                 # agentul tine minte fraza de protectie in sesiunea curenta
```

- Pune **fraza de protectie** (passphrase) pe cheia privata: daca iti e furat laptopul, cheia singura nu ajunge.
- Cheia **privata** nu se trimite nimanui, niciodata, nici adminului. Daca cineva ti-o cere, e o greseala sau un atac.
- O cheie per dispozitiv, nu una copiata peste tot: cand pierzi un laptop, revoci o singura linie.
- `ed25519` e alegerea implicita azi. RSA sub 3072 de biti si DSA sunt de evitat.

**Permisiunile conteaza**: sshd refuza in tacere cheile daca fisierele sunt prea deschise.

| Cale | Permisiuni |
|---|---|
| `~` (home) | fara scriere pentru grup/altii |
| `~/.ssh` | 700 |
| `~/.ssh/authorized_keys` | 600 |
| `~/.ssh/id_ed25519` (privata) | 600 |
| `~/.ssh/id_ed25519.pub` | 644 |

### sshd_config: minimul de intarire

```
PermitRootLogin no            # nimeni nu intra direct ca root; intri ca tine, apoi sudo
PasswordAuthentication no     # doar chei; botii care ghicesc parole raman pe dinafara
PubkeyAuthentication yes
AllowGroups ssh-users         # doar membrii acestui grup pot intra (RBAC la poarta)
MaxAuthTries 3
```

- Pentru fiecare optiune, sshd foloseste **prima** valoare gasita. O linie
  adaugata la sfarsit nu are efect daca optiunea apare deja mai sus.
- `sudo sshd -t` verifica sintaxa inainte de repornire. `sudo sshd -T` arata configuratia efectiva.
- Ca la PAM si sudoers: **tine sesiunea curenta deschisa** si testeaza din alt
  terminal inainte sa te deconectezi.

### Jurnale: cine a intrat, cine a incercat

```bash
who; w                         # cine e logat acum
last | head                    # ultimele sesiuni (din /var/log/wtmp)
sudo lastb | head              # incercari esuate (din /var/log/btmp)
lastlog                        # ultimul login al fiecarui cont
sudo journalctl -u ssh --since today      # jurnalul sshd pe sisteme cu systemd
sudo grep 'Failed password' /var/log/auth.log    # Debian/Ubuntu clasic
sudo grep 'sudo:' /var/log/auth.log              # cine a rulat ce cu sudo
```

In container nu ruleaza syslog, asa ca `/var/log/auth.log` nu exista; exersezi
pe `date/auth.log`, un extras realist. Adresele sunt din intervalele rezervate
pentru documentatie (203.0.113.0/24, 198.51.100.0/24, 192.0.2.0/24).

## Fa, nu citi

```bash
cd ~/users-lessons/08-ssh-audit
ssh-keygen -t ed25519 -N '' -f /tmp/cheie_test -C test; ls -l /tmp/cheie_test*
cat /tmp/cheie_test.pub; ssh-keygen -lf /tmp/cheie_test.pub; rm /tmp/cheie_test*
less date/auth.log
grep -c 'Failed password' date/auth.log; grep 'Accepted' date/auth.log
grep 'sudo:' date/auth.log | grep COMMAND
grep -E '^#?(PermitRootLogin|PasswordAuthentication|PubkeyAuthentication)' date/sshd_config
# daca ai reconstruit imaginea (openssh-server e instalat):
bash demo/sshd_local.sh              # porneste un sshd de test, intra cu cheie, vezi parola refuzata
```

Intrebari:
- In `date/auth.log`: de la ce adresa vine un atac de ghicire? Pe ce conturi
  incearca? De ce `PermitRootLogin no` face jumatate din atac inutil?
- Tot acolo: un login reusit cu parola vine dupa mai multe esecuri de la
  aceeasi adresa. Ce ai face cu acel cont?
- De ce e mai sigura o cheie cu passphrase decat o parola lunga, daca amandoua sunt "ceva ce tastezi"?

## Sarcini (verificate de ./test.sh)

1. `cheie.sh DIR` - genereaza in DIR o pereche ed25519 (`id_ed25519`,
   `id_ed25519.pub`) fara passphrase, cu comentariul `etti-lab`, si afiseaza
   amprenta ei. Daca perechea exista deja, **nu o suprascrie**; afiseaza doar amprenta.
2. `autorizeaza.sh CHEIE_PUB HOME` - adauga cheia publica in
   `HOME/.ssh/authorized_keys`, creand ce lipseste, cu permisiunile din tabel
   (700 / 600). Aceeasi cheie adaugata de doua ori apare o singura data.
3. `intareste.sh FISIER` - intr-o copie de `sshd_config` seteaza
   `PermitRootLogin no` si `PasswordAuthentication no`. Inlocuieste prima
   aparitie a optiunii (comentata sau nu) si sterge-le pe celelalte, ca sa
   ramana exact o linie activa pentru fiecare. Restul fisierului ramane neatins.
4. `esuate.sh AUTH_LOG` - pentru fiecare adresa IP cu `Failed password`,
   afiseaza `NUMAR IP`, descrescator dupa numar (la egalitate, dupa IP).

Verifica: `./test.sh`.
