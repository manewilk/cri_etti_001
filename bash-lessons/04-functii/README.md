# 04 - Functii: return vs exit, variabile locale

Scop: sa impachetezi logica in functii si sa nu te mai arzi cu `exit` intr-o
functie sau cu variabile globale suprascrise.

## Concept

```bash
function salut { echo "Salut, $1"; }      # stil bash
salut() { echo "Salut, $1"; }             # stil POSIX (prefera-l)
salut Cristi                              # apel: ca o comanda; argumentele sunt $1 $2 ...
```

- O functie **afiseaza** rezultatul (`echo`) si il capturezi cu `x=$(f)`.
- `return N` seteaza codul de iesire (0-255), **nu** o valoare. Il citesti cu `$?`.
- `exit` intr-o functie **inchide tot scriptul**, nu doar functia. Capcana!
- Variabilele sunt globale implicit. `local x` (sau `declare x` in functie)
  o face locala. Fara `local`, o functie iti poate strica variabilele din afara.

```bash
este_numar() { [[ $1 =~ ^-?[0-9]+$ ]]; }    # codul lui [[ ]] devine codul functiei
if este_numar "$x"; then ...; fi
```

Functiile pot fi puse intr-un fisier "biblioteca" si incarcate cu `source`.

## Fa, nu citi

```bash
cd ~/lessons/04-functii/demo
bash return-vs-exit.sh        # observa ca dupa exit nu se mai afiseaza nimic
bash local.sh                 # cu si fara local
source biblioteca.sh; maxim 3 9; este_numar 12 && echo "12 e numar"
este_numar abc || echo "abc nu e numar"
```

Intrebari:
- In `return-vs-exit.sh`, ce afiseaza `n=$(f_return)`? De ce `return` nu
  "returneaza" un text?
- Ce se intampla daca o functie e apelata inainte sa fie definita in fisier?

## Sarcini (verificate de ./test.sh)

Scrie `biblioteca.sh` (un fisier care se **surseaza**, nu se ruleaza) cu functiile:

1. `maxim A B` - afiseaza cel mai mare dintre doua numere intregi.
2. `este_numar X` - cod de iesire 0 daca X e un intreg (poate avea `-` in fata),
   altfel 1. Nu afiseaza nimic.
3. `repeta N TEXT` - afiseaza TEXT de N ori, fiecare pe linia lui.
4. `medie A B C ...` - afiseaza media intreaga a tuturor argumentelor
   (indicii: `$#` = numarul de argumente, `for x in "$@"`, `local`).

Verifica: `./test.sh`.
