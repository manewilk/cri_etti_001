#!/bin/bash
# Strica si repara reteaua, intentionat, cu tc netem.
#
#   ./retea.sh strica            -> 20% packet loss, 50 ms delay
#   ./retea.sh strica 30 200     -> 30% packet loss, 200 ms delay
#   ./retea.sh stare             -> ce regula e activa
#   ./retea.sh repara            -> inapoi la normal
#
# Implicit lucreaza pe interfata "lo" (localhost), ca sa poti face tot
# experimentul intr-un singur container. Pentru alta interfata:
#   IFACE=eth0 ./retea.sh strica
#
# Atentie: pe "lo" si request-ul, si response-ul trec prin aceeasi regula, deci
# un dus-intors are doua sanse sa se piarda.
set -euo pipefail

IFACE="${IFACE:-lo}"

case "${1:-}" in
    strica)
        loss="${2:-20}"
        delay="${3:-50}"
        sudo tc qdisc replace dev "$IFACE" root netem loss "${loss}%" delay "${delay}ms"
        echo "$IFACE: packet loss ${loss}%, delay ${delay} ms"
        ;;
    repara)
        sudo tc qdisc del dev "$IFACE" root 2>/dev/null || true
        echo "$IFACE: reparat"
        ;;
    stare)
        tc qdisc show dev "$IFACE"
        ;;
    *)
        sed -n '2,8p' "$0" | sed 's/^# \{0,1\}//'
        exit 1
        ;;
esac
