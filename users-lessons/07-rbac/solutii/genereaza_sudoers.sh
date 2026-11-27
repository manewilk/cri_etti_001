#!/bin/bash
awk -F, '
    NR > 1 && NF >= 2 { cmd[$1] = ($1 in cmd) ? cmd[$1] ", " $2 : $2 }
    END { for (r in cmd) print "%" r " ALL=(root) NOPASSWD: " cmd[r] }
' "${1:?comenzi.csv}" | LC_ALL=C sort
