#!/bin/bash
# Modulul e primul cuvant de forma pam_*.so (controlul poate avea mai multe cuvinte: [a=b c=d]).
awk -v tip="${2:?tip}" '
    $1 == tip { for (i = 2; i <= NF; i++) if ($i ~ /^pam_[a-z0-9_]+\.so$/) { print $i; break } }
' "${1:?fisier}"
