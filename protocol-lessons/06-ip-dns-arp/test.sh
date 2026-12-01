#!/bin/bash
source "$(dirname "$0")/../lib/test_lib.sh"
incepe_test "06 - IP: ip_header"

cere_program ip_header
for v in $(variante ip_header); do
    pregateste "$v" ip_header || continue

    verifica_egal "[$v] pachet TCP" \
        "versiune=4 ttl=64 protocol=TCP sursa=172.18.0.2 destinatie=93.184.216.34" \
        "$("${CMD[@]}" 450000281c46400040063c9bac1200025db8d822)"
    verifica_egal "[$v] pachet UDP catre 8.8.8.8" \
        "versiune=4 ttl=57 protocol=UDP sursa=10.0.0.7 destinatie=8.8.8.8" \
        "$("${CMD[@]}" 4500002000010000391167b60a00000708080808)"
    verifica_egal "[$v] pachet ICMP (ping)" \
        "versiune=4 ttl=128 protocol=ICMP sursa=192.168.1.10 destinatie=192.168.1.1" \
        "$("${CMD[@]}" 45000014000700008001b786c0a8010ac0a80101)"
done
sfarsit_test
