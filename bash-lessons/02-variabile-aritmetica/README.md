# 02 - Variabile, aritmetica si comparatii

Scop: sa stii cele trei feluri de "paranteze" din bash si cand il folosesti pe
fiecare. Aici gresesc toti incepatorii.

## Concept

**Aritmetica** se face in `(( ))`. Inauntru nu ai nevoie de `$`:

```bash
n=5
((n = n + 1)); ((n++)); ((n += 10))
echo $((n * 2))          # $(( )) returneaza valoarea
echo $((2 ** 10))        # putere; / e impartire intreaga; % rest
```

Atentie: `^` NU e putere, e XOR pe biti. `|` si `&` sunt OR/AND pe biti.
Bash lucreaza doar cu intregi. Pentru zecimale: `echo "3.5 * 2" | bc -l`.

**Trei feluri de test** pentru `if`:

| Forma | Pentru ce | Exemplu |
|---|---|---|
| `[ ... ]` | POSIX, vechi. Comparatie numerica: `-eq -ne -lt -le -gt -ge`. Siruri: `=`, `!=` | `[ "$a" -eq 5 ]` |
| `[[ ... ]]` | bash, mai sigur (nu are nevoie de ghilimele), suporta `&&`, `||`, `=~` regex, `==` cu glob | `[[ $s == a* ]]` |
| `(( ... ))` | numeric: `< <= > >= == !=` ca in C | `(( a > b ))` |

Capcana clasica: `[[ 10 > 9 ]]` e FALS, pentru ca `>` in `[[ ]]` compara
**siruri** (alfabetic "1" < "9"). Pentru numere folosesti `-gt` sau `(( ))`.

**declare** da "tipuri" variabilelor:

```bash
declare -i n=5          # intreg: n="abc" -> 0
declare -r PI=3          # readonly
declare -l mic="ABC"     # devine "abc"; -u -> majuscule
declare -a lista         # array indexat;    lista[0]=a; echo ${lista[@]}
declare -A dict          # array asociativ;  dict[cheie]=val; echo ${dict[cheie]}
```

## Fa, nu citi

```bash
cd ~/lessons/02-variabile-aritmetica/demo
bash aritmetica.sh      # prezice fiecare rezultat INAINTE sa te uiti
bash compara.sh 01 1    # "01" vs "1": text diferit, numeric egal
bash compara.sh 10 9    # vezi capcana cu > in [[ ]]
bash declare.sh
```

Intrebari:
- Ce da `echo $((7 / 2))`? Dar `echo $((7 % 2))`? Dar `echo "7 / 2" | bc -l`?
- Pune `set -x` la inceputul lui `aritmetica.sh`. Ce vezi? (asa depanezi scripturi)

## Sarcini (verificate de ./test.sh)

1. `calc.sh A OP B` - afiseaza rezultatul. OP poate fi `+ - x / %`
   (folosim `x` pentru inmultire, ca `*` e interpretat de shell drept "toate
   fisierele"). Impartirea e intreaga. Exemplu: `./calc.sh 7 x 6` -> `42`.
   Daca OP nu e cunoscut, afiseaza `operator necunoscut: OP` si iesi cu codul 1
   (`exit 1`). Indiciu: `case "$2" in "+") ...;; esac` (vezi si lectia 03).
2. `compara.sh A B` - afiseaza doua linii:
   ```
   text: egal|diferit
   numeric: egal|diferit
   ```
   Exemplu: `./compara.sh 01 1` -> `text: diferit` si `numeric: egal`.

Verifica: `./test.sh`.
