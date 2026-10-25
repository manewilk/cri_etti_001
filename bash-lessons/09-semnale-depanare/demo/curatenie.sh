#!/bin/bash
set -euo pipefail
tmp=$(mktemp /tmp/demo-XXXXXX)
trap 'rm -f "$tmp"; echo "sters $tmp"' EXIT
echo "lucrez cu $tmp"
date > "$tmp"
cat "$tmp"
false   # cu set -e scriptul se opreste aici; trap EXIT ruleaza oricum
echo "nu se ajunge aici"
