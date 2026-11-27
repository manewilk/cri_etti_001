#!/bin/bash
# Imparte conturile din sistem pe categorii, dupa UID si shell.
echo "--- root (UID 0):"
awk -F: '$3 == 0 {print "  " $1}' /etc/passwd
echo "--- conturi de sistem (UID 1-999):"
awk -F: '$3 >= 1 && $3 < 1000 {printf "  %-18s uid=%-5s %s\n", $1, $3, $7}' /etc/passwd
echo "--- oameni (UID 1000-65533):"
awk -F: '$3 >= 1000 && $3 < 65534 {printf "  %-18s uid=%-5s %s\n", $1, $3, $7}' /etc/passwd
echo "--- se pot loga cu shell (nu nologin/false):"
awk -F: '$7 !~ /(nologin|false)$/ {print "  " $1 " -> " $7}' /etc/passwd
