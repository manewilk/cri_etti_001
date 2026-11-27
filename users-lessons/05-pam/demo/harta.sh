#!/bin/bash
# Afiseaza stiva PAM a unui serviciu, cu @include desfacute recursiv.
serviciu=${1:-sudo}
desfa() {   # fisier, indentare
    local f=/etc/pam.d/$1 ind=$2 tip rest
    [[ -r $f ]] || { echo "${ind}(lipseste $f)"; return; }
    while read -r tip rest; do
        [[ -z $tip || $tip == \#* ]] && continue
        if [[ $tip == @include ]]; then
            echo "${ind}@include $rest:"
            desfa "$rest" "$ind    "
        else
            printf '%s%-9s %s\n' "$ind" "$tip" "$rest"
        fi
    done < "$f"
}
echo "Stiva PAM pentru '$serviciu' (/etc/pam.d/$serviciu):"
desfa "$serviciu" "  "
