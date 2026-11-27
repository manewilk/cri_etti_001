#!/bin/bash
f=${1:?fisier}
seteaza() {   # optiune valoare
    local tmp; tmp=$(mktemp)
    awk -v k="$1" -v v="$2" '
        $0 ~ "^[#[:space:]]*" k "[[:space:]]" {       # optiunea, comentata sau nu
            if (!facut) { print k " " v; facut = 1 }   # prima aparitie: inlocuita
            next                                       # restul: sterse
        }
        { print }
        END { if (!facut) print k " " v }
    ' "$f" > "$tmp" && cat "$tmp" > "$f"               # cat > pastreaza permisiunile fisierului
    rm -f "$tmp"
}
seteaza PermitRootLogin no
seteaza PasswordAuthentication no
