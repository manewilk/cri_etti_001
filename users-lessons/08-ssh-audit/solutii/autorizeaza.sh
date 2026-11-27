#!/bin/bash
pub=${1:?cheie publica}; h=${2:?home}
ak=$h/.ssh/authorized_keys
mkdir -p "$h/.ssh"; chmod 700 "$h/.ssh"
touch "$ak"; chmod 600 "$ak"
# -x: linia intreaga, -F: text literal (nu regex)
grep -qxF "$(cat "$pub")" "$ak" || cat "$pub" >> "$ak"
