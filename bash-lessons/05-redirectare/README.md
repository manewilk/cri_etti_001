# 05 - Redirectare, pipe-uri, here-doc, descriptori

Scop: sa stapanesti cele 3 fluxuri ale oricarui proces si sa le legi intre ele.
Asta e "superputerea" Linux-ului.

## Concept

Orice proces porneste cu 3 descriptori de fisier (file descriptors, fd):

| fd | nume | implicit |
|---|---|---|
| 0 | stdin (intrare) | tastatura |
| 1 | stdout (iesire) | ecran |
| 2 | stderr (erori) | ecran |

```bash
cmd > f        # stdout in f (suprascrie)        cmd >> f   # adauga
cmd 2> f       # stderr in f
cmd &> f       # ambele in f (bash); POSIX: cmd > f 2>&1
cmd 2>&1 | less   # trimite si erorile prin pipe (ordinea conteaza!)
cmd 2>/dev/null   # arunca erorile
cmd < f        # stdin din f
cmd1 | cmd2    # stdout-ul lui cmd1 devine stdin-ul lui cmd2
cmd | tee f    # pe ecran SI in fisier
```

**Here-doc**: text pe mai multe linii direct in script, trimis la stdin:

```bash
cat <<EOF
Salut $USER        # variabilele se expandeaza
EOF
cat <<'EOF'        # cu ghilimele: text literal, fara expansiune
$USER ramane asa
EOF
sort <<< "un singur rand"    # here-string
```

**exec** cu descriptori: deschizi fisiere pe fd-uri proprii (3-9):

```bash
exec 3< date.txt     # fd 3 citeste din date.txt
read -r prima <&3    # citeste o linie prin fd 3
exec 3<&-            # inchide
```

Ordinea redirectarilor: `cmd > f 2>&1` = erorile merg unde merge stdout (in f).
`cmd 2>&1 > f` = erorile merg pe ecran (unde era stdout cand s-a facut 2>&1).

## Fa, nu citi

```bash
cd ~/lessons/05-redirectare/demo
bash redirect.sh; cat stdout.txt; cat stderr.txt; cat ambele.txt
bash heredoc.sh
bash fd.sh
ls /etc /nu_exista 2>&1 | grep -c .     # numara liniile, inclusiv eroarea
ls /etc /nu_exista 2>/dev/null | wc -l  # fara eroare
lsof -p $$ | head                       # ce fisiere are deschise shell-ul tau
```

Intrebari:
- De ce `echo "text" > fisier` goleste fisierul chiar daca echo esueaza?
- `cat date.txt | grep x` vs `grep x date.txt` vs `grep x < date.txt`: care e
  "inutil"? (cauta "useless use of cat")

## Sarcini (verificate de ./test.sh)

1. `separa.sh` - ruleaza `ls /etc/hostname /nu_exista` si pune stdout in
   `iesire/ok.txt` si stderr in `iesire/err.txt` (creeaza folderul `iesire`).
2. `raport.sh NUME NIVEL` - afiseaza cu un here-doc exact:
   ```
   Pilot: NUME
   Nivel: NIVEL
   Generat de: raport.sh
   ```
3. `numara_linii.sh` - citeste stdin si afiseaza numarul de linii **ne-goale**.
   Trebuie sa mearga cu `printf 'a\n\nb\n' | ./numara_linii.sh` -> `2`.
   Fara `grep`/`wc`; foloseste `while read` si `[[ -n $linie ]]`.
4. `log.sh MESAJ` - adauga (nu suprascrie) la `iesire/jurnal.log` o linie
   `AAAA-LL-ZZ HH:MM:SS MESAJ` si o afiseaza si pe ecran (indiciu: `tee -a`).

Verifica: `./test.sh`.
