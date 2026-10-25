#!/bin/bash
pilot=${1:-Cristi}
echo "--- here-doc cu expansiune:"
cat <<EOF
Pilot:  $pilot
Home:   $HOME
Data:   $(date +%F)
EOF
echo "--- here-doc literal (EOF intre ghilimele):"
cat <<'EOF'
Pilot:  $pilot
Home:   $HOME
EOF
echo "--- here-doc ca intrare pentru alta comanda (sort):"
sort <<EOF
cires
banana
mar
EOF
echo "--- while read dintr-un here-doc:"
while read -r axa valoare; do
    echo "rate pe $axa = $valoare"
done <<EOF
roll 800
pitch 800
yaw 650
EOF
