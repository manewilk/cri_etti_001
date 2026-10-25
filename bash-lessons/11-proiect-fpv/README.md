# 11 - Proiect: analiza unui log de zbor FPV, doar cu bash si awk

Scop: sa pui cap la cap tot ce ai invatat intr-o unealta reala. Rezultatul
e un script care citeste un CSV de zbor si scoate un raport. Acelasi lucru il
face in Python proiectul `fpv-analytics/` din repo; aici il faci "la mana" ca
sa intelegi ce calculeaza.

## Datele

`date/zbor_lin.csv` si `date/zbor_pompat.csv`: 20 s de zbor la 20 Hz, coloane
`t,throttle,roll,pitch,yaw,gyro_roll`. Throttle e 0..1, stick-urile -1..1,
gyro in grade/s. Primul e un zbor "curat", al doilea are **pompaj de gaz**
(oscilatii rapide pe throttle) si **hunting** (micro-corectii pe roll).

```bash
cd ~/lessons/11-proiect-fpv
head -3 date/zbor_pompat.csv
awk -F, 'NR>1 {print $2}' date/zbor_pompat.csv | sort -n | tail -3
```

## Metricile pe care le calculezi

1. **durata** = ultimul `t` minus primul `t` (secunde, 2 zecimale).
2. **throttle mediu** si **maxim** (3 zecimale).
3. **pompaj** = numarul de **schimbari de directie** ale throttle-ului
   (diferenta `thr[i] - thr[i-1]` isi schimba semnul) impartit la durata,
   adica inversari pe secunda (2 zecimale). Ignora diferentele sub 0.005
   (zgomot). Un pilot calm are < 1/s; pompajul da > 3/s.
4. **hunting roll** = media valorii absolute a lui `roll[i] - roll[i-1]`,
   inmultita cu 100 (2 zecimale). Linie fluida = mic.
5. **rata maxima gyro_roll** in grade/s (valoare absoluta, 1 zecimala).

## Sarcina (verificata de ./test.sh)

`analiza_zbor.sh [-j] CSV...` - pentru fiecare fisier primit afiseaza un bloc:

```
== zbor_pompat.csv
durata_s: 19.95
throttle_mediu: 0.568
throttle_max: 0.945
pompaj_inversari_pe_s: 5.01
hunting_roll: 5.94
gyro_roll_max: 543.5
```

(pentru `zbor_lin.csv` astepti pompaj ~0.35 si hunting ~3.00; testul verifica
cu toleranta). Cu
optiunea `-j` afiseaza in schimb o singura linie JSON per fisier:

```
{"fisier":"zbor_pompat.csv","durata_s":19.95,"throttle_mediu":0.543,...}
```

Cerinte: `set -euo pipefail`, `getopts` pentru `-j`, o functie `analizeaza`
care primeste fisierul, iar fisier inexistent -> mesaj pe stderr si cod 2.
Calculul in **awk** (un singur program awk care face totul e ideal; `NR==1`
pentru antet, variabile `prev_thr`, `prev_roll`, `prev_diff`, `END` pentru raport).

Indicii:
- `awk -v json="$json"` ca sa trimiti optiunea in awk.
- semnul schimbat: `(d > 0 && prev_d < 0) || (d < 0 && prev_d > 0)`.
- valoare absoluta in awk: `function abs(x) { return x < 0 ? -x : x }`.
- JSON in awk: `printf "{\"fisier\":\"%s\",\"durata_s\":%.2f,...}\n", ...`.

Dupa ce trece testul, ruleaza-l si pe un log real exportat din
`fpv-analytics/` si compara cu ce spune Python.

Verifica: `./test.sh`.
