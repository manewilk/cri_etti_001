# Bash si Linux, invatate facand

12 lectii scurte. Fiecare are:

- `README.md` - conceptul in 10-20 de randuri, apoi "Fa, nu citi": comenzi de rulat si de stricat;
- `demo/` - scripturi mici de rulat si modificat;
- **sarcini** la final, verificate automat de `./test.sh` din lectie;
- `solutii/` - solutii de referinta. Uita-te doar dupa ce ai incercat. Serios.

Lectiile sunt inspirate din exercitiile cursului "Linux: Bash Shells and Scripts"
(LinkedIn Learning), dar scripturile sunt rescrise cu exemple din lumea ta
(drone, loguri de zbor, retea). Materialele originale nu sunt in repo.

## Cum lucrezi

In containerul `etti-an1` (recomandat; toate uneltele exista, inclusiv `shellcheck`):

```bash
cd etti-an1
docker compose run --rm shell
cd ~/lessons/00-orientare
cat README.md          # sau: less README.md
```

Sau direct in orice Linux / WSL2 / Git Bash (unele lectii cer Linux adevarat:
`ps -ely`, `getopt` GNU, `stat -c`, `/proc`).

Pentru fiecare lectie:

1. Citeste conceptul (5 minute).
2. Ruleaza tot ce e la "Fa, nu citi". Schimba ceva. Ruleaza iar.
3. Raspunde la intrebari in capul tau sau intr-un fisier `notite.md`.
4. Scrie scripturile cerute la "Sarcini" **in folderul lectiei**.
5. `./test.sh` pana trece totul. `./test.sh` iti spune exact ce a asteptat si ce a primit.
6. Compara cu `solutii/`. Daca a ta e diferita dar trece testul, e la fel de buna.

Progresul general: `./test_all.sh` din acest folder.

## Lectiile

| # | Lectia | Ce inveti | Timp |
|---|---|---|---|
| 00 | [Orientare](00-orientare/) | terminal, pwd/ls/cd, man, Tab, istoric | 30 min |
| 01 | [Primul script](01-primul-script/) | shebang, chmod +x, echo, variabile, source vs rulare | 30 min |
| 02 | [Variabile si aritmetica](02-variabile-aritmetica/) | `(( ))`, `[ ]` vs `[[ ]]`, declare, array-uri | 45 min |
| 03 | [Control flow](03-control-flow/) | if/test, case, for, while, read | 60 min |
| 04 | [Functii](04-functii/) | return vs exit, local, biblioteci sursate | 45 min |
| 05 | [Redirectare](05-redirectare/) | stdin/stdout/stderr, pipe, tee, here-doc, exec fd | 60 min |
| 06 | [Parametri si expansiuni](06-parametri-expansiuni/) | `$@`, shift, `${v:-}`, `${v%.*}`, `${v##*/}` | 60 min |
| 07 | [Text: grep, sed, awk](07-text-grep-sed-awk/) | filtrare, inlocuire, calcule pe coloane, sort/uniq | 90 min |
| 08 | [Optiuni](08-optiuni-getopts/) | getopts, getopt, de ce eval e periculos | 45 min |
| 09 | [Semnale si depanare](09-semnale-depanare/) | trap, kill, set -euo pipefail, set -x, shellcheck | 60 min |
| 10 | [Linux admin](10-linux-admin/) | permisiuni, utilizatori, procese, find, tar, cron | 90 min |
| 11 | [Proiect FPV](11-proiect-fpv/) | tot ce ai invatat: analiza unui log de zbor in awk | 2 h |

Dupa 11, treci la `../fpv-analytics/`: acelasi lucru facut in Python, in Docker,
pe loguri reale din Liftoff, cu feedback de la Claude.

## Reguli de aur (le vei intalni in fiecare lectie)

1. Pune variabilele intre ghilimele: `"$fisier"`, nu `$fisier`.
2. `set -euo pipefail` la inceputul scripturilor serioase.
3. `shellcheck script.sh` inainte sa rulezi ceva important.
4. `rm -rf` cu o variabila: gandeste-te ce se intampla daca variabila e goala.
5. `man comanda` si `comanda --help` sunt mai rapide decat Google.
