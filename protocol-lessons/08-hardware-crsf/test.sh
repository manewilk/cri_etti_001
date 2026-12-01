#!/bin/bash
source "$(dirname "$0")/../lib/test_lib.sh"
incepe_test "08 - Hardware: crsf_legatura"

cere_program crsf_legatura
for v in $(variante crsf_legatura); do
    pregateste "$v" crsf_legatura || continue

    verifica_egal "[$v] frame bun" "rssi=-62 lq=100 putere=3" \
        "$("${CMD[@]}" c80c143e4664080004033a6407d5)"
    verifica_egal "[$v] alt frame bun (semnal slab)" "rssi=-95 lq=71 putere=5" \
        "$("${CMD[@]}" c80c145f6347020102055a50037f)"

    out="$("${CMD[@]}" c80c143e4664080004033a6507d5)"; cod=$?
    verifica_egal "[$v] un bit rasturnat -> crc"       "frame invalid: crc" "$out"
    verifica_egal "[$v] un bit rasturnat -> cod 1"     "1"                  "$cod"
    verifica_egal "[$v] nu incepe cu 0xC8 -> sync"     "frame invalid: sync" \
        "$("${CMD[@]}" c70c143e4664080004033a6407d5)"
    verifica_egal "[$v] lipseste un octet -> length"  "frame invalid: length" \
        "$("${CMD[@]}" c80c143e4664080004033a6407)"
    verifica_egal "[$v] frame de canale -> type"        "frame invalid: type" \
        "$("${CMD[@]}" c81816e0031ff8c0073ef0810f7ce0031ff8c0073ef0810f7cad)"
done
sfarsit_test
