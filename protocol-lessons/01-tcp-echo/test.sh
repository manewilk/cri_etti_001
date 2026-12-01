#!/bin/bash
source "$(dirname "$0")/../lib/test_lib.sh"
incepe_test "01 - TCP echo: ora_server"

cere_program ora_server
for v in $(variante ora_server); do
    pregateste "$v" ora_server || continue
    porneste_server tcp 9100 "${CMD[@]}" || continue

    # nc citeste pana cand serverul inchide conexiunea
    r1="$(timeout 3 nc 127.0.0.1 9100 < /dev/null)"
    verifica_regex "[$v] raspunde cu HH:MM:SS" '^[0-9]{2}:[0-9]{2}:[0-9]{2}$' "$r1"
    verifica_egal  "[$v] ora e cea a sistemului (pana la minut)" "$(date +%H:%M)" "${r1:0:5}"

    r2="$(timeout 3 nc 127.0.0.1 9100 < /dev/null)"
    verifica_regex "[$v] raspunde si celui de-al doilea client" '^[0-9]{2}:[0-9]{2}:[0-9]{2}$' "$r2"
    opreste
done
sfarsit_test
