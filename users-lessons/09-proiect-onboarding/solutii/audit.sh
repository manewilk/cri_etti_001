#!/bin/bash
getent passwd | awk -F: '$3 >= 1000 && $3 < 65534 {print $1}' | sort | while read -r u; do
    grupuri=$(id -nG "$u" | tr ' ' '\n' | grep -vx "$u" | sort | paste -sd, -)
    if [[ $(sudo passwd -S "$u" < /dev/null | awk '{print $2}') == P ]]; then stare=activ; else stare=blocat; fi
    echo "$u:$grupuri:$stare"
done
