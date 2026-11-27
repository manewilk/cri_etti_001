#!/bin/bash
d=${1:?folder}
mkdir -p "$d"
[[ -f $d/id_ed25519 ]] || ssh-keygen -q -t ed25519 -N '' -C etti-lab -f "$d/id_ed25519"
ssh-keygen -lf "$d/id_ed25519.pub"
