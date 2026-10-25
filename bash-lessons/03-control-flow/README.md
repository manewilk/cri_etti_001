# 03 - Decizii si bucle: if, case, for, while, read

Scop: sa controlezi fluxul. Dupa lectia asta poti scrie scripturi "adevarate".

## Concept

`if` nu testeaza "adevarat/fals", testeaza **codul de iesire al unei comenzi**:
0 inseamna succes (adevarat), orice altceva e esec (fals). `[ ]`, `[[ ]]` si
`(( ))` sunt doar comenzi care returneaza 0 sau 1. De aceea merge si:

```bash
if grep -q root /etc/passwd; then echo "exista root"; fi
if ! test -w /etc/hosts; then echo "nu pot scrie in hosts"; fi
echo $?        # codul de iesire al ultimei comenzi
```

Teste de fisiere: `-f` fisier, `-d` folder, `-e` exista, `-r -w -x` drepturi,
`-s` nu e gol. Siruri: `-z` gol, `-n` nu e gol.

```bash
case "$raspuns" in            # potrivire pe sabloane (glob), nu regex
    da|DA|d|y)  echo "ok" ;;
    [nN]*)      echo "nu" ;;  # orice incepe cu n sau N
    *)          echo "altceva" ;;
esac

for f in *.txt; do echo "$f"; done          # peste fisiere
for i in {1..5}; do echo "$i"; done          # interval
for i in $(seq 0 10 100); do ...; done       # cu pas
for ((i = 0; i < 5; i++)); do ...; done      # stil C

while read -r linie; do echo "> $linie"; done < fisier.txt   # linie cu linie
while (( n < 10 )); do ((n++)); done
until ping -c1 -W1 8.8.8.8 &>/dev/null; do sleep 1; done     # pana reuseste
```

`read -r a b c` imparte linia in cuvinte: primele in `a`, `b`, restul in `c`.
`-r` opreste interpretarea backslash-urilor; foloseste-l mereu.

## Fa, nu citi

```bash
cd ~/lessons/03-control-flow/demo
bash ifthen.sh; bash ifthen.sh /nu/exista
bash for.sh
printf 'poate\nnu\n' | bash case.sh     # raspunsuri trimise prin pipe
bash case.sh                              # raspunzi tu de la tastatura
bash while-read.sh < date.txt
```

Intrebari:
- In `for.sh`, ce se intampla cu `for f in *.xyz` cand nu exista niciun `.xyz`?
  (indiciu: `shopt -s nullglob`)
- De ce `cat fisier | while read l; do n=$((n+1)); done; echo $n` afiseaza 0 sau
  gol? (indiciu: pipe = subshell; comparativ cu `while ... done < fisier`)

## Sarcini (verificate de ./test.sh)

1. `clasifica.sh N` - afiseaza `negativ` daca N < 0, `zero` daca e 0,
   `mic` daca 1..9, `mare` daca >= 10.
2. `meniu.sh` - citeste de la stdin raspunsuri pana primeste unul valid:
   `da`, `DA`, `d`, `y` -> afiseaza `OK` si se opreste;
   `nu`, `NU`, `n` -> afiseaza `Anulat` si se opreste;
   altceva -> afiseaza `Raspunde da sau nu` si citeste din nou.
3. `tabla.sh N` - tabla inmultirii cu N, 10 linii: `N x 1 = N` ... `N x 10 = ...`.
4. `numara.sh FISIER` - afiseaza cate linii din FISIER incep cu `#`
   (comentarii). Fara `grep -c`; foloseste `while read` si `[[ $linie == \#* ]]`.
   Atentie: `read` taie spatiile de la inceputul liniei (din cauza variabilei
   `IFS`), deci `  # indentat` ar fi numarat gresit. Foloseste `IFS= read -r linie`
   ca sa pastrezi linia exact cum e.

Verifica: `./test.sh`.
