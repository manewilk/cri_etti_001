#!/bin/bash
echo "scriptul: $0"
echo "numar argumente: $#"
echo "primul: $1   al doilea: $2"
echo "--- toate, cu \"\$@\" (fiecare argument separat):"
for x in "$@"; do echo "  [$x]"; done
echo "--- shift arunca primul:"
shift
echo "acum primul e: $1, raman $# argumente"
