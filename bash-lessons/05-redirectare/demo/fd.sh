#!/bin/bash
printf 'linia 1\nlinia 2\nlinia 3\n' > date.txt
exec 3< date.txt                 # deschid date.txt pe fd 3
read -r a <&3; echo "prima citire pe fd3: $a"
read -r b <&3; echo "a doua citire pe fd3: $b (continua de unde a ramas)"
echo "descriptorii deschisi de acest shell (PID $$):"
ls -l /proc/$$/fd
exec 3<&-                        # inchid fd 3
echo "--- salvez stdout in fd 4, inchid stdout, restaurez"
exec 4>&1
exec 1>&-
echo "asta se pierde (stdout inchis)" 2>/dev/null
exec 1>&4
echo "stdout restaurat"
rm -f date.txt
