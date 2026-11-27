#!/bin/bash
u=${1:?user}; g=${2:?grup}
getent group "$g" >/dev/null || sudo groupadd "$g"
if id "$u" &>/dev/null; then
    sudo usermod -aG "$g" "$u"          # -a: adauga, nu inlocui
else
    sudo useradd -m -s /bin/bash -c "student ETTI" -G "$g" "$u"
fi
