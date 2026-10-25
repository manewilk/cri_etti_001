#!/bin/bash
# Solutia lectiei 00. Ruleaza din folderul lectiei: bash solutii/rezolvare.sh
mkdir -p sandbox/proiect/src sandbox/proiect/docs sandbox/proiect/test
ls -la /etc | head -5 > sandbox/proiect/docs/comenzi.txt
whatis ls > sandbox/man_ls.txt
basename "$SHELL" > sandbox/raspuns.txt
