#!/bin/bash
set -euo pipefail
u=${1:?user}; arhiva=${2:?folder de arhiva}
if ! id "$u" &>/dev/null; then echo "nu exista: $u" >&2; exit 1; fi

home=$(getent passwd "$u" | cut -d: -f6)
sudo mkdir -p "$arhiva"
sudo tar czf "$arhiva/$u.tar.gz" -C "$(dirname "$home")" "$(basename "$home")"
sudo chmod 600 "$arhiva/$u.tar.gz"

# -L blocheaza parola, -e 1 expira contul (ziua 1 dupa 1970), -G "" scoate toate grupurile suplimentare
sudo usermod -L -e 1 -s /usr/sbin/nologin -G "" "$u"
echo "dezactivat: $u"
