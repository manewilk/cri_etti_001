# 03 - su vs sudo

Scop: sa stii exact ce face fiecare, cand o folosesti pe care, si sa eviti
capcanele clasice (mediu, redirectare, `sudo su`). 45 de minute. **Doar in container.**

## Concept

Amandoua te lasa sa rulezi ceva ca alt utilizator. Diferenta e **a cui parola**
se cere si **cine decide** ce ai voie.

| | `su` (substitute user) | `sudo` (superuser do) |
|---|---|---|
| Parola ceruta | a contului **tinta** (a lui root) | a **ta** |
| Cine are voie | oricine stie parola tintei | cine e trecut in `/etc/sudoers` |
| Ce primesti | un shell intreg ca tinta | o singura comanda (sau un shell, daca regula permite) |
| Granularitate | totul sau nimic | pe comenzi: "dan poate reporni doar serviciul X" |
| Jurnal | "ana a devenit root", atat | fiecare comanda, cine, cand, din ce folder |
| Retragerea accesului | schimbi parola de root pentru toti | stergi o linie |

De asta in firme root **nu are parola** (pe Ubuntu e blocata din instalare) si
tot accesul trece prin `sudo`: nu exista o parola comuna de impartit, fiecare
actiune are un nume langa ea, iar accesul unui om se retrage fara sa-i afecteze
pe ceilalti.

### Formele pe care le vei folosi

```bash
su ana              # shell ca ana, dar cu mediul TAU (HOME, PATH, folderul curent)
su - ana            # shell de LOGIN ca ana: mediu curat, ca si cum s-ar fi logat ea
su -c 'comanda' ana # o singura comanda
su -                # devii root (cere parola lui root)

sudo comanda        # o comanda ca root
sudo -u ana comanda # o comanda ca ana
sudo -i             # shell de login ca root (echivalentul lui su -)
sudo -iu ana        # shell de login ca ana
sudo -s             # shell ca root, pastrand mediul tau
sudo -l             # ce am voie sa rulez?
sudo -k             # uita parola retinuta (implicit o tine minte 15 minute)
sudo -n comanda     # nu intreba parola; esueaza daca ar fi nevoie (bun in scripturi)
sudoedit /etc/hosts # editeaza un fisier al lui root cu editorul tau, fara editor ca root
```

`sudo su -` functioneaza, dar e un obicei prost: in jurnal ramane doar "a rulat
su", nu si ce a facut dupa. Foloseste `sudo -i` daca chiar ai nevoie de shell,
si `sudo comanda` in rest.

### Trei capcane

1. **Redirectarea o face shell-ul tau, nu sudo.**
   `sudo echo x > /etc/fisier` esueaza: `echo` ruleaza ca root, dar `>` e deschis
   de shell-ul tau, care nu e root. Solutia: `echo x | sudo tee /etc/fisier`.
2. **Mediul se schimba.** `sudo` reseteaza `PATH` la `secure_path` din sudoers si
   arunca majoritatea variabilelor. `sudo -E` le pastreaza (daca regula permite).
   `sudo echo $HOME` afiseaza home-ul **tau**: variabila e inlocuita inainte sa porneasca sudo.
3. **`cd` nu merge cu sudo.** `sudo cd /root` nu are sens: `cd` e o comanda
   interna a shell-ului. Foloseste `sudo ls /root` sau `sudo -i`.

### Cine sunt, de fapt

Un proces are un UID **real** (cine l-a pornit) si unul **efectiv** (cu ce
drepturi ruleaza). `sudo` le seteaza pe amandoua la tinta, dar iti lasa urma in
variabile: `SUDO_USER`, `SUDO_UID`, `SUDO_COMMAND`. In bash, `$EUID` e UID-ul efectiv.

```bash
if (( EUID != 0 )); then echo "trebuie rulat ca root" >&2; exit 1; fi
```

## Fa, nu citi

```bash
cd ~/users-lessons/03-su-sudo
sudo -l                              # ce ai voie in container (tot, fara parola)
bash demo/su_vs_sudo.sh              # aceeasi comanda, in toate formele
bash demo/mediu.sh                   # ce se intampla cu HOME, PATH, variabilele tale
bash demo/redirectare.sh             # capcana cu > si rezolvarea cu tee
sudo -u nobody whoami; sudo -u nobody id
sudo sh -c 'echo $SUDO_USER a rulat $SUDO_COMMAND'
su -                                 # cere parola lui root. O stii? Exista una?
sudo passwd -S root
```

Intrebari:
- `su -` in container nu te lasa. De ce? (`sudo passwd -S root`)
- Ce diferenta vezi intre `su ana -c pwd` si `su - ana -c pwd` in demo?
- De ce e `NOPASSWD: ALL` (ca in container) acceptabil intr-un laborator si
  inacceptabil pe un server? Ce se intampla daca cineva iti gaseste laptopul deblocat?

## Sarcini (verificate de ./test.sh)

1. `cine.sh` - afiseaza trei linii:
   `efectiv: NUME` (utilizatorul cu drepturile caruia ruleaza),
   `chemat_de: NUME` (cine a tastat comanda: `SUDO_USER` daca exista, altfel tot el),
   `prin_sudo: da` sau `prin_sudo: nu`.
2. `doar_root.sh` - daca nu ruleaza ca root: mesaj `trebuie rulat ca root` pe
   **stderr** si cod 1. Ca root: afiseaza `ok root`. Indiciu: `$EUID`.
3. `scrie_root.sh FISIER TEXT` - scrie TEXT (o linie) in FISIER, care se afla
   intr-un folder al lui root. Scriptul e rulat **fara** sudo si nu afiseaza nimic.
4. `ca_user.sh USER` - afiseaza trei linii obtinute ca USER intr-un shell de
   login: numele (`whoami`), `$HOME` si folderul curent (`pwd`). Ultimele doua
   trebuie sa fie home-ul lui USER, nu al tau.

Verifica: `./test.sh`.
