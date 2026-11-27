#!/bin/bash
# Ancorat la sfarsit de linie ($): nu atinge variantele cu "trust" sau "deny group=".
sed -i -E 's/^#[[:space:]]*(auth[[:space:]]+required[[:space:]]+pam_wheel\.so)[[:space:]]*$/\1/' "${1:?fisier}"
