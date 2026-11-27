#!/bin/bash
export DRONA=quad5
echo "--- fara sudo:"
echo "  HOME=$HOME  DRONA=$DRONA"
echo "  PATH=$PATH"
echo "--- sudo sh -c '...' (variabilele sunt evaluate de shell-ul lui root):"
sudo sh -c 'echo "  HOME=$HOME  DRONA=$DRONA  USER=$USER"; echo "  PATH=$PATH"'
echo "--- sudo -E pastreaza mediul tau:"
sudo -E sh -c 'echo "  DRONA=$DRONA"'
echo "--- sudo -H / -i schimba HOME la al tintei:"
sudo -i sh -c 'echo "  HOME=$HOME pwd=$(pwd)"'
echo "--- capcana: aici \$HOME e inlocuit de shell-ul TAU, inainte sa porneasca sudo:"
sudo echo "  HOME=$HOME"
echo "--- urmele lasate de sudo:"
sudo env | grep '^SUDO_' | sed 's/^/  /'
echo "--- PATH-ul de sub sudo vine din sudoers (Defaults secure_path):"
sudo grep -rh secure_path /etc/sudoers /etc/sudoers.d 2>/dev/null | sed 's/^/  /'
