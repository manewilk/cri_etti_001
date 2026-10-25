# 09 - Semnale, trap, depanare, scripturi robuste

Scop: scripturi care se opresc curat, nu lasa gunoi in urma si iti spun unde
au crapat.

## Concept

**Semnale**: mesaje trimise proceselor. `Ctrl+C` = SIGINT (2), `kill PID` =
SIGTERM (15, "te rog opreste-te"), `kill -9 PID` = SIGKILL (nu poate fi prins),
`Ctrl+\` = SIGQUIT. Lista: `kill -l`. Pseudo-semnalul `EXIT` se declanseaza
la orice iesire din script, `ERR` la orice comanda care esueaza.

```bash
trap 'rm -f "$tmp"' EXIT                 # curatenie garantata, orice s-ar intampla
trap 'echo "intrerupt"; exit 130' INT    # reactie la Ctrl+C
trap '' QUIT                             # ignora semnalul
tmp=$(mktemp)                            # fisier temporar sigur
```

**Procese in fundal**: `cmd &` porneste in fundal, `$!` e PID-ul lui,
`wait $!` asteapta, `jobs`, `fg`, `bg`, `kill %1`. `nohup cmd &` supravietuieste
inchiderii terminalului. `sleep 100 & kill $!`.

**Modul strict** (pune-l la inceputul oricarui script serios):

```bash
set -euo pipefail
# -e: iesi la prima comanda care esueaza
# -u: variabila nedefinita = eroare (prinde typo-uri: $FISEIR)
# -o pipefail: un pipe esueaza daca ORICE comanda din el esueaza, nu doar ultima
```

**Depanare**: `bash -x script.sh` sau `set -x` / `set +x` in jurul unei zone;
afiseaza fiecare comanda dupa expansiune, prefixata cu `+`. `bash -n script.sh`
verifica doar sintaxa. `shellcheck script.sh` gaseste greselile clasice
(e instalat in container). `echo "DEBUG: x=[$x]" >&2` e si el depanare.

## Fa, nu citi

```bash
cd ~/lessons/09-semnale-depanare/demo
bash trap.sh            # apasa Ctrl+C in timpul lui; apoi Ctrl+\ ; observa
bash curatenie.sh; ls /tmp/demo-* 2>/dev/null || echo "nimic ramas in /tmp"
bash -n buggy.sh        # eroare de sintaxa? unde?
shellcheck buggy.sh     # ce mai gaseste?
bash -x strict.sh /etc/hostname
bash strict.sh /nu/exista; echo "cod: $?"
sleep 30 & echo "PID in fundal: $!"; jobs; kill %1; jobs
```

Intrebari:
- De ce `trap ... EXIT` e mai bun decat `rm` la finalul scriptului?
- `set -e` NU opreste scriptul daca o comanda esueaza intr-un `if` sau cu `||`.
  De ce are sens asta?
- Ce afiseaza `false | true; echo $?` cu si fara `set -o pipefail`?

## Sarcini (verificate de ./test.sh)

1. `curat.sh` - creeaza un fisier temporar cu `mktemp`, afiseaza calea lui pe
   prima linie, scrie ceva in el, apoi iese. Fisierul trebuie sa fie **sters**
   la iesire, prin `trap ... EXIT` (testul verifica ca nu mai exista).
2. `robust.sh FISIER` - cu `set -euo pipefail`. Daca FISIER nu exista: mesaj pe
   stderr care contine `nu exista` si cod de iesire 2. Daca exista: afiseaza
   `linii: N` (numarul de linii). Fara argument: mesaj pe stderr, cod 2.
3. `buggy_fixed.sh` - copiaza `demo/buggy.sh`, repara cele **3 greseli** (una de
   sintaxa, una de ghilimele, una de logica), astfel incat
   `./buggy_fixed.sh "fisier cu spatii.txt"` afiseaza `creat: fisier cu spatii.txt`
   si `total: 1`, si `shellcheck buggy_fixed.sh` nu raporteaza nimic.
4. `fundal.sh` - porneste `sleep 30` in fundal, afiseaza `pornit: PID`, il
   opreste cu `kill`, asteapta (`wait`), apoi afiseaza `oprit`. Testul verifica
   ca procesul nu mai exista.

Verifica: `./test.sh`.
