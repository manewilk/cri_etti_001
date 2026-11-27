#!/bin/bash
set -euo pipefail
g=${1:?grup}; shift
if (( $# == 0 )); then echo "dau cel putin o comanda" >&2; exit 1; fi
for c in "$@"; do
    if [[ $c != /* ]]; then echo "comanda fara cale absoluta, refuz: $c" >&2; exit 1; fi
done

lista=$(printf '%s, ' "$@"); lista=${lista%, }
tmp=$(mktemp); trap 'rm -f "$tmp"' EXIT
echo "%$g ALL=(root) NOPASSWD: $lista" > "$tmp"

if ! visudo -cf "$tmp" >/dev/null; then echo "fragment invalid, nu instalez" >&2; exit 1; fi
sudo install -o root -g root -m 0440 "$tmp" "/etc/sudoers.d/rol-$g"
