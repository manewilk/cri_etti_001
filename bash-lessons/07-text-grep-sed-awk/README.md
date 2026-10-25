# 07 - Prelucrare de text: grep, sed, awk si prietenii

Scop: sa scoti informatie din fisiere text (loguri, CSV) in cateva comenzi
inlantuite. Aici vezi de ce exista pipe-urile.

## Concept

```bash
head -3 f; tail -5 f; tail -f jurnal.log     # -f: urmareste in timp real
wc -l f                                       # linii; -w cuvinte; -c bytes
sort -t, -k2 -n f                             # sorteaza dupa coloana 2, numeric (-r invers)
cut -d, -f1,3 f                               # coloanele 1 si 3
tr 'a-z' 'A-Z' < f; tr -d '\r' < f            # traduce / sterge caractere
sort f | uniq -c | sort -rn                   # frecvente (uniq cere sortare)
```

**grep** - cauta linii: `grep -i` ignora majuscule, `-v` inverseaza, `-c` numara,
`-n` numar de linie, `-r` recursiv, `-E` regex extins (`+ ? | ()`), `-o` doar
potrivirea, `-q` tacut (doar codul de iesire).

**sed** - editor de flux, linie cu linie:
```bash
sed 's/vechi/nou/' f          # prima aparitie pe fiecare linie; s/.../.../g toate
sed -n '2,4p' f               # doar liniile 2-4 (-n = nu afisa implicit)
sed '1d' f                    # sterge linia 1 (antetul)
sed '/^$/d' f                 # sterge liniile goale
sed 's/, */,/g' f             # "virgula + spatii" -> virgula
sed -i.bak 's/a/b/' f         # modifica fisierul, pastreaza f.bak
```

**awk** - limbaj pentru coloane. Fiecare linie e impartita in `$1 $2 ...`
(`$0` e toata linia), `NR` = numarul liniei, `NF` = cate coloane, `-F,` separator:
```bash
awk -F, 'NR > 1 {print $2}' f                       # coloana 2, fara antet
awk -F, 'NR > 1 && $2 > 0.5 {print $1, $2}' f       # filtru
awk -F, 'NR > 1 {s += $2} END {print s / (NR - 1)}' f   # medie
awk -F, 'NR > 1 && $2 > max {max = $2} END {print max}' f
awk '{print NF}' f                                  # cate campuri are fiecare linie
```

Regula practica: grep **gaseste**, sed **inlocuieste**, awk **calculeaza pe coloane**.

## Fa, nu citi

```bash
cd ~/lessons/07-text-grep-sed-awk
grep ERROR date/jurnal.log; grep -c WARN date/jurnal.log
grep -oE '[0-9]\.[0-9]V' date/jurnal.log | sort | uniq -c
sed -n '3,5p' date/zbor.csv; sed '1d' date/zbor.csv | head -2
awk -F, 'NR>1 {print $1, $2*100 "%"}' date/zbor.csv
awk -F, 'NR>1 && $2>0.6' date/zbor.csv
bash demo/statistici.sh date/zbor.csv
cat -A date/murdar.csv            # vezi spatiile si liniile goale
```

Intrebari:
- De ce `sort | uniq` si nu doar `uniq`? Testeaza pe `printf 'a\nb\na\n'`.
- `grep -E 'a|b'` vs `grep 'a|b'`: de ce difera? (regex de baza vs extins)

## Sarcini (verificate de ./test.sh)

Toate primesc fisierul ca `$1`. Testul le ruleaza pe fisierele din `date/`.

1. `top_throttle.sh CSV` - afiseaza cele 3 linii (fara antet) cu throttle maxim,
   descrescator. Indicii: `sed 1d`, `sort -t, -k2 -nr`, `head -3`.
2. `medie.sh CSV COL` - media coloanei COL (numar de coloana, 1 = prima),
   fara antet, cu 2 zecimale: `printf "%.2f\n"` in awk. Pentru `zbor.csv 2` -> `0.53`, pentru `zbor.csv 5` -> `0.01`.
3. `curata.sh CSV` - scoate liniile goale (sau doar cu spatii) si spatiile de
   dupa virgule. Pe `murdar.csv` rezultatul are 4 linii si prima e `t,throttle,roll`.
4. `erori.sh LOG` - pentru fiecare nivel (INFO/WARN/ERROR) afiseaza `NIVEL N`,
   sortat descrescator dupa N. Pe `jurnal.log`: `INFO 4` prima linie, apoi
   `WARN 2` si `ERROR 2` in orice ordine.

Verifica: `./test.sh`.
