# 06 - Parametri pozitionali si expansiuni de parametri

Scop: sa prelucrezi argumente si siruri direct in bash, fara `sed`/`awk`
pentru lucruri simple. Aici e cel mai mare castig de productivitate.

## Concept

**Parametri pozitionali**: `$0` scriptul, `$1`..`$9`, `${10}` (acolade de la 10),
`$#` cate sunt, `"$@"` toate (fiecare separat, foloseste-l mereu cu ghilimele),
`shift` arunca `$1` si muta restul la stanga.

**Expansiuni** (toate incep cu `${`):

| Sintaxa | Ce face | Exemplu (p=/usr/local/bin/zbor.tar.gz) |
|---|---|---|
| `${v:-x}` | v sau x daca v e goala/nedefinita | `${1:-pilot}` |
| `${v:=x}` | la fel, dar si atribuie lui v | |
| `${v:?msg}` | eroare + exit daca v e goala | `${1:?lipseste fisierul}` |
| `${v:+x}` | x daca v NU e goala | |
| `${#v}` | lungimea | `${#p}` -> 27 |
| `${v:3}` `${v:3:2}` | subsir de la pozitia 3 (2 caractere) | |
| `${v#sablon}` | taie cel mai scurt prefix | `${p#*/}` -> usr/local/bin/zbor.tar.gz |
| `${v##sablon}` | taie cel mai lung prefix | `${p##*/}` -> zbor.tar.gz (basename) |
| `${v%sablon}` | taie cel mai scurt sufix | `${p%.*}` -> /usr/local/bin/zbor.tar |
| `${v%%sablon}` | taie cel mai lung sufix | `${p%%.*}` -> /usr/local/bin/zbor |
| `${v/a/b}` `${v//a/b}` | inlocuieste prima / toate | `${p//\//_}` |
| `${v^^}` `${v,,}` | MAJUSCULE / minuscule | |
| `${!v}` | indirect: valoarea variabilei al carei nume e in v | |

Memo: `#` e la stanga lui `$` pe tastatura (taie din stanga), `%` e la dreapta.

**Array-uri**: `a=(x y z)`, `${a[0]}`, `${a[@]}` toate, `${#a[@]}` cate,
`${a[@]:1:2}` felie, `a+=(w)` adauga, `"${!a[@]}"` indicii.

## Fa, nu citi

```bash
cd ~/lessons/06-parametri-expansiuni/demo
bash pozitionali.sh unu doi trei "patru cinci"
bash expansiuni.sh
bash expansiuni.sh /home/ubuntu/work/fpv/zbor_01.bbl
bash implicit.sh; FISIER=/etc/hosts bash implicit.sh
```

Intrebari:
- Ce diferenta e intre `$@` si `$*` cu ghilimele? Testeaza cu
  `for x in "$@"` si `for x in "$*"` in `pozitionali.sh`.
- `${v:-x}` vs `${v-x}`: cand difera? (indiciu: v definita dar goala)

## Sarcini (verificate de ./test.sh)

1. `cale.sh CALE` - pentru `/a/b/zbor.tar.gz` afiseaza 4 linii:
   ```
   dir: /a/b
   fisier: zbor.tar.gz
   baza: zbor
   ext: tar.gz
   ```
   Doar cu expansiuni (fara `dirname`/`basename`/`cut`).
2. `argumente.sh ARG...` - prima linie `numar: N`, apoi cate o linie `i: ARG`
   pentru fiecare argument, numerotate de la 1. Un argument cu spatii ramane
   un singur argument.
3. `redenumeste.sh EXT_VECHE EXT_NOUA FISIER...` - pentru fiecare fisier care
   se termina in `.EXT_VECHE`, afiseaza `FISIER -> FISIER_cu_ext_noua`; pe
   celelalte le ignora. Nu redenumeste nimic (e un "dry run"). Indiciu:
   `[[ $f == *.$veche ]]` si `${f%.$veche}.$noua`.
4. `cere.sh` - foloseste `${1:?...}` ca sa afiseze pe stderr un mesaj care
   contine `lipseste` si sa iasa cu cod diferit de 0 cand nu primeste argument;
   cu argument afiseaza `ok: ARG`.

Verifica: `./test.sh`.
