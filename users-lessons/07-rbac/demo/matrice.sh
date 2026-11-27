#!/bin/bash
# Matricea permisiune x utilizator, calculata din cele doua CSV-uri.
d="$(dirname "$0")/../date"
awk -F, '
    FNR == 1 { next }
    NR == FNR { rol[$1] = rol[$1] " " $2; useri[$1] = 1; next }       # utilizatori.csv
    { toate[$2] = 1; da[$1, $2] = 1 }                                 # roluri.csv: da[rol, permisiune]
    END {
        np = asorti(toate, p); nu = asorti(useri, u)
        printf "%-24s", "permisiune"; for (i = 1; i <= nu; i++) printf " %-5s", u[i]; print ""
        for (j = 1; j <= np; j++) {
            printf "%-24s", p[j]
            for (i = 1; i <= nu; i++) {
                are = "."
                n = split(rol[u[i]], r, " ")
                for (k = 1; k <= n; k++) if ((r[k], p[j]) in da) are = "DA"
                printf " %-5s", are
            }
            print ""
        }
        print ""
        for (i = 1; i <= nu; i++) printf "%-6s roluri:%s\n", u[i], rol[u[i]]
    }' "$d/utilizatori.csv" "$d/roluri.csv"
