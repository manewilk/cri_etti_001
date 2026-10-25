#!/bin/bash
declare -i numar=5
numar="abc"
echo "declare -i, apoi numar=abc -> numar=$numar"
declare -l mic="ABCdef"; declare -u mare="ABCdef"
echo "declare -l: $mic   declare -u: $mare"
declare -r CONST="fix"
CONST="altceva" 2>/dev/null || echo "readonly: nu se poate schimba CONST (ramane $CONST)"
declare -a motoare=("fata-stanga" "fata-dreapta" "spate-stanga" "spate-dreapta")
echo "array: ${motoare[1]} ; toate: ${motoare[*]} ; numar: ${#motoare[@]}"
declare -A rate
rate[roll]=800; rate[pitch]=800; rate[yaw]=650
for axa in "${!rate[@]}"; do echo "rate[$axa] = ${rate[$axa]} deg/s"; done
