#!/bin/bash
# Biblioteca comuna pentru test.sh din fiecare lectie.
# Folosire (in test.sh):
#   source "$(dirname "$0")/../lib/test_lib.sh"
#   incepe_test "01 - TCP echo"
#   cere_program ora_server
#   for v in $(variante ora_server); do
#       pregateste "$v" ora_server || continue      # seteaza CMD
#       porneste_server tcp 9100 "${CMD[@]}" || continue
#       verifica_egal "[$v] descriere" "asteptat" "obtinut"
#       opreste
#   done
#   sfarsit_test
#
# O sarcina poate fi rezolvata in Python (nume.py), in C++ (nume.cpp) sau in
# ambele. Testul verifica tot ce gaseste.
#
# Cu argumentul --solutii, programele sunt cautate in solutii/ in loc de
# folderul lectiei. Asa verificam ca testele si solutiile sunt corecte.

_TESTE_OK=0
_TESTE_ESUATE=0
_NUME_TEST=""
_PID_SRV=""
_TMP_TEST="$(mktemp -d)"

DIR_LECTIE="$(cd "$(dirname "${BASH_SOURCE[1]}")" && pwd)"
DIR_CANDIDAT="$DIR_LECTIE"
for arg in "$@"; do
    if [[ $arg == "--solutii" ]]; then
        DIR_CANDIDAT="$DIR_LECTIE/solutii"
    fi
done

incepe_test() {
    _NUME_TEST="$1"
    echo "=== Test: $_NUME_TEST"
    echo "    programe din: $DIR_CANDIDAT"
}

_ok()   { _TESTE_OK=$((_TESTE_OK + 1));         echo "  [ok]   $1"; }
_fail() { _TESTE_ESUATE=$((_TESTE_ESUATE + 1)); echo "  [FAIL] $1"; shift; for l in "$@"; do echo "         $l"; done; }

# verifica_egal "descriere" "asteptat" "obtinut"
verifica_egal() {
    if [[ "$2" == "$3" ]]; then _ok "$1"; else _fail "$1" "asteptat: $2" "obtinut:  $3"; fi
}

# verifica_contine "descriere" "text cautat" "text in care cautam"
verifica_contine() {
    if [[ "$3" == *"$2"* ]]; then _ok "$1"; else _fail "$1" "trebuia sa contina: $2" "obtinut: $3"; fi
}

# verifica_regex "descriere" "regex" "text"
verifica_regex() {
    if [[ "$3" =~ $2 ]]; then _ok "$1"; else _fail "$1" "trebuia sa respecte regex: $2" "obtinut: $3"; fi
}

# variante "nume" -> afiseaza "py" si/sau "cpp", dupa ce fisiere exista
variante() {
    [[ -f "$DIR_CANDIDAT/$1.py"  ]] && echo py
    [[ -f "$DIR_CANDIDAT/$1.cpp" ]] && echo cpp
    return 0
}

# Daca nu exista nici nume.py, nici nume.cpp: FAIL si iesi.
cere_program() {
    if [[ -z "$(variante "$1")" ]]; then
        _fail "programul $1 exista" "creeaza $DIR_CANDIDAT/$1.py sau $1.cpp (vezi README.md)"
        sfarsit_test
    fi
}

# pregateste "py|cpp" "nume" -> seteaza array-ul CMD cu comanda de rulat.
# Pentru cpp compileaza intai, intr-un folder temporar.
pregateste() {
    local v="$1" nume="$2"
    if [[ $v == py ]]; then
        CMD=(python3 -u "$DIR_CANDIDAT/$nume.py")
        return 0
    fi
    if ! g++ -std=c++17 -o "$_TMP_TEST/$nume" "$DIR_CANDIDAT/$nume.cpp" 2> "$_TMP_TEST/err"; then
        _fail "[$v] $nume.cpp se compileaza" "$(head -5 "$_TMP_TEST/err")"
        return 1
    fi
    CMD=("$_TMP_TEST/$nume")
}

# porneste_server tcp|udp port comanda... -> porneste in fundal si asteapta
# pana cand portul chiar asculta (maxim 5 secunde).
porneste_server() {
    local proto="$1" port="$2"; shift 2
    "$@" > "$_TMP_TEST/srv.out" 2>&1 &
    _PID_SRV=$!
    local flag=-ltn
    [[ $proto == udp ]] && flag=-lun
    for _ in $(seq 50); do
        if ss "$flag" | grep -q ":$port "; then return 0; fi
        kill -0 "$_PID_SRV" 2>/dev/null || break
        sleep 0.1
    done
    _fail "serverul asculta pe portul $port ($proto)" \
          "$(tail -3 "$_TMP_TEST/srv.out")" \
          "indiciu: 'Address already in use' = lipseste SO_REUSEADDR sau portul e ocupat (ss -tulpn)"
    opreste
    return 1
}

opreste() {
    if [[ -n $_PID_SRV ]]; then
        kill "$_PID_SRV" 2>/dev/null
        wait "$_PID_SRV" 2>/dev/null
        _PID_SRV=""
    fi
}

_curata() { opreste; rm -rf "$_TMP_TEST"; }
trap _curata EXIT

sfarsit_test() {
    echo "--- $_NUME_TEST: $_TESTE_OK ok, $_TESTE_ESUATE esuate"
    if [[ $_TESTE_ESUATE -eq 0 ]]; then exit 0; else exit 1; fi
}
