#!/bin/bash
source "$(dirname "$0")/../lib/test_lib.sh"
incepe_test "05 - Retea stricata: udp_ping"

ECHO="$DIR_LECTIE/demo/udp_echo_pierde.py"

cere_program udp_ping
for v in $(variante udp_ping); do
    pregateste "$v" udp_ping || continue
    PING=("${CMD[@]}")

    # 1. Server care raspunde la tot
    porneste_server udp 9004 python3 -u "$ECHO" 0 || continue
    out="$(timeout 10 "${PING[@]}" 9004 10)"
    verifica_egal "[$v] fara pierderi: ultima linie" "trimise=10 primite=10 pierdute=0" "$(tail -1 <<< "$out")"
    opreste

    # 2. Server care ignora fiecare a doua datagrama
    porneste_server udp 9004 python3 -u "$ECHO" || continue
    out="$(timeout 10 "${PING[@]}" 9004 10)"
    verifica_egal "[$v] una din doua pierduta: ultima linie" "trimise=10 primite=5 pierdute=5" "$(tail -1 <<< "$out")"
    opreste

    # 3. Niciun server: totul e pierdut, dar programul nu se blocheaza
    out="$(timeout 10 "${PING[@]}" 9004 4)"
    verifica_egal "[$v] fara server: ultima linie" "trimise=4 primite=0 pierdute=4" "$(tail -1 <<< "$out")"
done
sfarsit_test
