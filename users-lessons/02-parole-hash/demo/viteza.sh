#!/bin/bash
# Cat dureaza N hash-uri? Atacatorul trebuie sa faca miliarde.
N=100
cronometru() {   # eticheta, comanda...
    local eticheta=$1 t0 t1; shift
    t0=$(date +%s%N)
    for ((i = 0; i < N; i++)); do "$@" >/dev/null; done
    t1=$(date +%s%N)
    printf '%-10s %6d ms pentru %d hash-uri\n' "$eticheta" $(( (t1 - t0) / 1000000 )) "$N"
}
cronometru md5      openssl passwd -1 -salt abcdefgh parola
cronometru sha512   openssl passwd -6 -salt abcdefgh parola
cronometru yescrypt mkpasswd -m yescrypt parola
echo
echo "Masuratoarea include pornirea procesului, deci diferenta reala e mult mai mare:"
echo "pe o placa video, MD5-crypt merge la milioane/s, yescrypt la cateva mii/s."
