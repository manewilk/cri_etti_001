#!/bin/bash
source "$(dirname "$0")/../lib/test_lib.sh"
incepe_test "04 - UDP: udp_numarat"

# Trimite fiecare argument ca datagrama, asteapta raspunsul dupa fiecare.
client() {
    python3 - "$@" <<'EOF'
import socket, sys
s = socket.socket(socket.AF_INET, socket.SOCK_DGRAM)
s.settimeout(2)
out = []
for m in sys.argv[1:]:
    s.sendto(m.encode(), ("127.0.0.1", 9300))
    try:
        out.append(s.recvfrom(1024)[0].decode())
    except socket.timeout:
        out.append("TIMEOUT")
print("|".join(out))
EOF
}

cere_program udp_numarat
for v in $(variante udp_numarat); do
    pregateste "$v" udp_numarat || continue
    porneste_server udp 9300 "${CMD[@]}" || continue

    verifica_egal "[$v] trei datagrame, numerotate"        "1:unu|2:doi|3:trei" "$(client unu doi trei)"
    verifica_egal "[$v] alt client: numaratoarea continua" "4:patru"            "$(client patru)"
    opreste
done
sfarsit_test
