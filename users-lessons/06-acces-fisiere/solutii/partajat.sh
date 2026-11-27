#!/bin/bash
d=${1:?folder}; g=${2:?grup}
sudo mkdir -p "$d"
sudo chown root:"$g" "$d"
sudo chmod 2770 "$d"
