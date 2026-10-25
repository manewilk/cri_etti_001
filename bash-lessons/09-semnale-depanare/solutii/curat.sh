#!/bin/bash
set -euo pipefail
tmp=$(mktemp)
trap 'rm -f "$tmp"' EXIT
echo "$tmp"
echo "date temporare" > "$tmp"
