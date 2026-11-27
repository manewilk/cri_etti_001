#!/bin/bash
# Biblioteca comuna pentru test.sh din fiecare lectie.
# Folosire (in test.sh):
#   source "$(dirname "$0")/../lib/test_lib.sh"
#   incepe_test "01 - primul script"
#   verifica_egal "descriere" "asteptat" "obtinut"
#   verifica_fisier_exista "descriere" "cale"
#   sfarsit_test
#
# Daca test.sh primeste argumentul --solutii, scripturile sunt cautate in
# subfolderul solutii/ in loc de folderul lectiei. Asa verificam ca testele
# si solutiile de referinta sunt corecte.

_TESTE_OK=0
_TESTE_ESUATE=0
_NUME_TEST=""

# Folderul in care se cauta scripturile studentului (sau solutiile)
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
    echo "    scripturi din: $DIR_CANDIDAT"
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

verifica_fisier_exista()   { if [[ -f "$2" ]]; then _ok "$1"; else _fail "$1" "lipseste fisierul: $2"; fi; }
verifica_folder_exista()   { if [[ -d "$2" ]]; then _ok "$1"; else _fail "$1" "lipseste folderul: $2"; fi; }
verifica_fisier_lipseste() { if [[ ! -e "$2" ]]; then _ok "$1"; else _fail "$1" "nu trebuia sa existe: $2"; fi; }
verifica_executabil()      { if [[ -x "$2" ]]; then _ok "$1"; else _fail "$1" "nu e executabil (chmod +x): $2"; fi; }

# verifica_cod_iesire "descriere" cod_asteptat cod_obtinut
verifica_cod_iesire() {
    if [[ "$2" -eq "$3" ]]; then _ok "$1"; else _fail "$1" "cod de iesire asteptat: $2" "obtinut: $3"; fi
}

# Daca scriptul studentului lipseste, marcheaza toate testele ca FAIL si iesi.
cere_script() {
    if [[ ! -f "$DIR_CANDIDAT/$1" ]]; then
        _fail "scriptul $1 exista" "creeaza $DIR_CANDIDAT/$1 (vezi README.md)"
        sfarsit_test
    fi
}

sfarsit_test() {
    echo "--- $_NUME_TEST: $_TESTE_OK ok, $_TESTE_ESUATE esuate"
    if [[ $_TESTE_ESUATE -eq 0 ]]; then exit 0; else exit 1; fi
}

# --- specific users-lessons ---------------------------------------------
# Lectiile care modifica sistemul (useradd, sudoers, PAM) se testeaza doar in
# containerul etti-an1: acolo ai sudo fara parola si nu strici nimic real.
source "$(dirname "${BASH_SOURCE[0]}")/laborator.sh"
cere_laborator() {
    local motiv
    if ! motiv="$(_verifica_laborator)"; then
        _fail "mediu de laborator" "$motiv"
        sfarsit_test
    fi
}

# verifica_esec "descriere" cod_obtinut  -> trece daca codul NU e 0
verifica_esec() {
    if [[ "$2" -ne 0 ]]; then _ok "$1"; else _fail "$1" "trebuia sa esueze (cod diferit de 0)" "obtinut: 0"; fi
}
