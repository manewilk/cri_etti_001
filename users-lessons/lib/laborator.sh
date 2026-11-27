#!/bin/bash
# Paza pentru scripturile care modifica sistemul (conturi, sudoers, PAM).
# Folosire in demo-uri:
#   source "$(dirname "$0")/../../lib/laborator.sh"; doar_in_laborator
#
# Trec doar in container (exista /.dockerenv) si doar cu sudo fara parola.
# Daca stii ce faci si vrei sa rulezi pe o masina virtuala de test:
#   ETTI_FORTEAZA=1 bash demo/ceva.sh

_verifica_laborator() {
    if [[ ! -f /.dockerenv && -z ${ETTI_FORTEAZA:-} ]]; then
        echo "nu esti in containerul etti-an1 (cd etti-an1 && docker compose run --rm shell)"
        return 1
    fi
    if ! sudo -n true 2>/dev/null; then
        echo "ai nevoie de sudo fara parola (in containerul etti-an1 exista deja)"
        return 1
    fi
}

doar_in_laborator() {
    local motiv
    if ! motiv="$(_verifica_laborator)"; then
        echo "STOP: $motiv" >&2
        echo "Scriptul acesta creeaza conturi si modifica /etc. Nu il rula pe laptopul tau." >&2
        exit 1
    fi
}
