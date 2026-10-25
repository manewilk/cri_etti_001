#!/bin/bash
echo "eu: $(whoami) $$"
echo "parinte: $PPID"
echo "procese: $(( $(ps -e | wc -l) - 1 ))"
