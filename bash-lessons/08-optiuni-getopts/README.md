# 08 - Optiuni de linie de comanda: getopts, getopt, eval

Scop: scripturile tale sa accepte `-v`, `-o fisier`, `--help` ca orice unealta
Linux. Si sa intelegi de ce `eval` e periculos.

## Concept

**getopts** (builtin bash, portabil, doar optiuni scurte):

```bash
verbose=0; iesire=""
while getopts ":vo:h" opt; do       # ":" la inceput = gestionez eu erorile
    case $opt in                    # "o:" = optiunea o cere un argument
        v) verbose=1 ;;
        o) iesire=$OPTARG ;;
        h) echo "Folosire: $0 [-v] [-o FISIER] ARG..."; exit 0 ;;
        :) echo "optiunea -$OPTARG cere un argument" >&2; exit 2 ;;
        \?) echo "optiune necunoscuta: -$OPTARG" >&2; exit 2 ;;
    esac
done
shift $((OPTIND - 1))               # arunca optiunile; raman argumentele
echo "verbose=$verbose iesire=$iesire restul: $*"
```

**getopt** (program GNU din util-linux, suporta `--optiuni-lungi`): mai
puternic, dar nu e pe macOS implicit. Vezi `demo/getopt-lung.sh`.

**eval** executa un sir ca pe o comanda. Util cand chiar construiesti comenzi
dinamic, periculos cand sirul vine de la utilizator:

```bash
c="ls -s | sort -n"
$c           # NU merge cum crezi: "|" si "sort" devin argumente pentru ls
eval "$c"    # merge: sirul e re-parsat ca o linie de comanda
```

Regula: daca ai nevoie de `eval`, probabil exista o solutie mai sigura
(array-uri, functii). Niciodata `eval` pe input extern.

## Fa, nu citi

```bash
cd ~/lessons/08-optiuni-getopts/demo
bash getopts.sh -v -o rezultat.txt zbor1.csv zbor2.csv
bash getopts.sh -o                 # lipseste argumentul
bash getopts.sh -x                 # optiune necunoscuta
bash getopts.sh -h
bash getopt-lung.sh --verbose --output=r.txt --dry-run a b
bash eval.sh
```

Intrebari:
- De ce `getopts` are nevoie de `shift $((OPTIND - 1))`? Ce ramane in `$@` fara el?
- Ruleaza `bash -x getopts.sh -v a`. Urmareste cum se schimba `OPTIND`.

## Sarcini (verificate de ./test.sh)

1. `backup.sh [-n] [-v] -s SURSA -d DEST` - un "plan de backup" care doar
   afiseaza, nu copiaza nimic. Reguli:
   - `-s` si `-d` sunt obligatorii; daca lipseste una, mesaj pe stderr care
     contine `obligatoriu` si cod de iesire 2.
   - afiseaza exact `backup: SURSA -> DEST`.
   - cu `-v` afiseaza inainte o linie `verbose: activ`.
   - cu `-n` afiseaza la final `mod: simulare`.
   - optiune necunoscuta -> stderr contine `necunoscuta`, cod 2.
2. `suma.sh [-m MULTIPLICATOR] N...` - afiseaza suma numerelor, inmultita
   cu MULTIPLICATOR (implicit 1). `./suma.sh -m 2 1 2 3` -> `12`.

Verifica: `./test.sh`.
