# 00 - Orientare in terminal

Scop: sa te simti acasa in terminal inainte sa scrii vreun script. 20-30 minute.

## Concept

Shell-ul (bash) e un program care citeste o linie, o imparte in cuvinte, primul
cuvant e comanda, restul sunt argumente, si o executa. Atat. Tot ce urmeaza in
lectii se bazeaza pe asta.

```
pwd                  # unde sunt (print working directory)
ls -la               # ce e aici, inclusiv fisiere ascunse (.bashrc)
cd ~/lessons         # ~ = home-ul tau; cd fara argument = acasa; cd - = inapoi
mkdir -p a/b/c       # -p creeaza si parintii, nu da eroare daca exista
touch fisier.txt     # fisier gol (sau actualizeaza data)
cp, mv, rm           # copiaza, muta/redenumeste, sterge (rm nu are cos de gunoi!)
cat fisier           # afiseaza; less fisier = pagineaza (q = iesire)
```

Trei lucruri care te fac de 10x mai rapid:

1. **Tab** completeaza nume de fisiere si comenzi. Apasa de doua ori ca sa vezi variantele.
2. **Sageata sus / Ctrl+R** cauta in istoric. `history | tail` arata ultimele comenzi.
3. **man comanda** e manualul. `man ls`, apoi `/` cauta in pagina, `q` iese.
   Pentru un rezumat scurt: `whatis ls` sau `ls --help | head`.

## Fa, nu citi

Ruleaza fiecare linie si uita-te la rezultat. Schimba ceva, ruleaza iar.

```bash
cd ~/lessons/00-orientare
ls -l; ls -la; ls -lh /etc | head
echo $HOME $USER $SHELL
type ls; type cd; type echo       # unele sunt programe, altele sunt in bash
which bash; ls -l /bin/bash
man -k "list directory"           # cauta in toate manualele
```

Intrebari la care sa raspunzi singur (verifica in container):

- De ce `cd` nu poate fi un program separat? (indiciu: `type cd`)
- Ce diferenta e intre `ls -l` si `ls -la`? Ce inseamna `.` si `..`?
- Ce face `rm -rf sandbox`? De ce e periculos cu o variabila goala: `rm -rf $DIR/`?

## Sarcini (verificate de ./test.sh)

Toate in folderul acestei lectii; creeaza un folder `sandbox` pentru ele.

1. Cu **o singura comanda** creeaza `sandbox/proiect/src`, `sandbox/proiect/docs`,
   `sandbox/proiect/test`.
2. Salveaza primele 5 linii din `ls -la /etc` in `sandbox/proiect/docs/comenzi.txt`
   (indiciu: `|` si `>`; le explicam complet in lectia 05, acum doar foloseste-le).
3. Salveaza in `sandbox/man_ls.txt` descrierea de o linie a comenzii `ls`
   (indiciu: `whatis ls`).
4. Scrie in `sandbox/raspuns.txt` un singur cuvant: numele shell-ului tau, asa
   cum il arata `basename $SHELL`.

Verifica: `./test.sh`. Solutia e in `solutii/rezolvare.sh`, uita-te dupa ce incerci.
