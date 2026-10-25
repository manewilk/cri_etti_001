#!/bin/bash
f_return() {
    echo "in f_return"
    return 3
    echo "nu se afiseaza (dupa return)"
}
f_exit() {
    echo "in f_exit"
    exit 7
    echo "nu se afiseaza (dupa exit)"
}
f_return
echo "dupa f_return, codul \$? = $?"
n=$(f_return)
echo "n capturat din f_return = [$n]  (return NU pune valoare in n; echo da)"
f_exit
echo "ASTA NU SE MAI AFISEAZA: exit a inchis scriptul"
