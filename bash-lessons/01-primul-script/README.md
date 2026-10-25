# 01 - Primul script

Scop: un fisier text devine program. Shebang, permisiuni, echo, variabile,
diferenta dintre a rula si a "sursa" un script.

## Concept

```bash
#!/bin/bash            # linia 1 = shebang: cu ce interpretor se ruleaza fisierul
echo "Salut"           # echo afiseaza argumentele
```

Ca sa-l rulezi direct (`./script.sh`) are nevoie de bitul de executie:
`chmod +x script.sh`. Fara el merge doar `bash script.sh`.

Variabile: `NUME=valoare` (fara spatii in jurul `=`), citire cu `$NUME` sau
`${NUME}`. Pune `"$NUME"` intre ghilimele cand valoarea poate contine spatii.

**Rulare vs source.** `./set.sh` porneste un proces nou (copil): variabilele
setate acolo mor cu el. `source set.sh` (sau `. set.sh`) ruleaza liniile in
shell-ul curent, deci variabilele raman. Asta e motivul pentru care `.bashrc`
e "sursat", nu rulat.

## Fa, nu citi

```bash
cd ~/lessons/01-primul-script/demo
cat hello.sh; bash hello.sh; ./hello.sh        # a doua da "Permission denied"?
chmod +x hello.sh; ./hello.sh; ls -l hello.sh  # acum ai x in permisiuni
bash echo-variante.sh                          # -n, -e, -E: observa diferentele
cat set.sh afiseaza-a.sh afiseaza-b.sh
bash afiseaza-a.sh                             # ruleaza set.sh -> A gol
bash afiseaza-b.sh                             # source set.sh -> A are valoare
```

Intrebari:
- Ce se intampla daca scrii `A = 10` (cu spatii)? Incearca.
- De ce `echo "Pret: $5"` nu afiseaza ce vrei? (indiciu: `$5` e al 5-lea argument)
- Ruleaza `env | head` si `set | head`. Care e diferenta dintre o variabila
  obisnuita si una exportata (`export A=1`)? Testeaza cu `bash -c 'echo $A'`.

## Sarcini (verificate de ./test.sh)

Scrie scripturile in folderul lectiei si fa-le executabile.

1. `salut.sh` - afiseaza `Salut, <nume>!` unde `<nume>` e primul argument
   (`$1`). Daca nu primeste argument, foloseste `pilot`.
   Indiciu: `${1:-pilot}` (expansiunea "valoare implicita", detaliata in lectia 06).
2. `info.sh` - afiseaza exact 3 linii, in ordinea asta:
   ```
   user: <utilizatorul curent>
   dir: <folderul curent>
   data: <data de azi in format AAAA-LL-ZZ>
   ```
   Indicii: `$USER`, `$PWD`, `date +%F`, iar pentru a pune rezultatul unei
   comenzi intr-o linie: `$(comanda)`.

Verifica: `./test.sh`.
