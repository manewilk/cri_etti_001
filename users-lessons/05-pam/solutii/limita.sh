#!/bin/bash
u=${1:?user}; n=${2:?numar}
echo "$u hard nproc $n" | sudo tee "/etc/security/limits.d/90-$u.conf" >/dev/null
