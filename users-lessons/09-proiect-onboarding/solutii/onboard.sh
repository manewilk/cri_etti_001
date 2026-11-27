#!/bin/bash
set -euo pipefail
csv=${1:?dau fisierul CSV}

# Citim CSV-ul pe descriptorul 3, ca sudo sa nu poata consuma stdin-ul buclei.
while IFS=, read -r user nume rol <&3 || [[ -n ${user:-} ]]; do
    rol=${rol%$'\r'}                                   # fisier venit de pe Windows
    if [[ -z $user || $user == user || $user == \#* ]]; then continue; fi

    getent group "$rol" >/dev/null || sudo groupadd "$rol"
    if id "$user" &>/dev/null; then
        sudo usermod -aG "$rol" "$user"
        echo "exista: $user ($rol)"
    else
        sudo useradd -m -s /bin/bash -c "$nume" -G "$rol" "$user"
        sudo chmod 750 "/home/$user"
        sudo chage -M 90 -d 0 "$user"                  # expira la 90 de zile; schimba la primul login
        echo "creat: $user ($rol)"
    fi
done 3< "$csv"
