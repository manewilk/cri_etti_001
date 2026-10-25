#!/bin/bash
# Analiza simpla a unui log de zbor FPV (CSV: t,throttle,roll,pitch,yaw,gyro_roll)
set -euo pipefail

json=0
while getopts ":j" opt; do
    case $opt in
        j)  json=1 ;;
        \?) echo "optiune necunoscuta: -$OPTARG" >&2; exit 2 ;;
    esac
done
shift $((OPTIND - 1))
(( $# >= 1 )) || { echo "folosire: $0 [-j] CSV..." >&2; exit 2; }

analizeaza() {
    local f=$1
    if [[ ! -f $f ]]; then
        echo "eroare: $f nu exista" >&2
        return 2
    fi
    awk -F, -v json="$json" -v nume="${f##*/}" '
        function abs(x) { return x < 0 ? -x : x }
        NR == 1 { next }
        {
            n++
            t = $1; thr = $2; roll = $3; g = abs($6)
            if (n == 1) { t0 = t; thr_max = thr; g_max = g }
            t1 = t
            thr_sum += thr
            if (thr > thr_max) thr_max = thr
            if (g > g_max) g_max = g
            if (n > 1) {
                d = thr - prev_thr
                if (abs(d) >= 0.005) {
                    if ((d > 0 && prev_d < 0) || (d < 0 && prev_d > 0)) inversari++
                    prev_d = d
                }
                hunt_sum += abs(roll - prev_roll); hunt_n++
            }
            prev_thr = thr; prev_roll = roll
        }
        END {
            durata = t1 - t0
            thr_med = thr_sum / n
            pompaj = (durata > 0) ? inversari / durata : 0
            hunting = (hunt_n > 0) ? 100 * hunt_sum / hunt_n : 0
            if (json)
                printf "{\"fisier\":\"%s\",\"durata_s\":%.2f,\"throttle_mediu\":%.3f,\"throttle_max\":%.3f,\"pompaj_inversari_pe_s\":%.2f,\"hunting_roll\":%.2f,\"gyro_roll_max\":%.1f}\n",
                    nume, durata, thr_med, thr_max, pompaj, hunting, g_max
            else {
                printf "== %s\n", nume
                printf "durata_s: %.2f\n", durata
                printf "throttle_mediu: %.3f\n", thr_med
                printf "throttle_max: %.3f\n", thr_max
                printf "pompaj_inversari_pe_s: %.2f\n", pompaj
                printf "hunting_roll: %.2f\n", hunting
                printf "gyro_roll_max: %.1f\n", g_max
            }
        }
    ' "$f"
}

cod=0
for f in "$@"; do
    analizeaza "$f" || cod=$?
done
exit "$cod"
