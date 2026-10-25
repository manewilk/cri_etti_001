#!/bin/bash
# Test de fum pentru fpv-analytics. Ruleaza din folderul fpv-analytics, cu Docker pornit:
#   bash tests/smoke.sh
# 1. analyze pe exemplul Liftoff si pe cel generic
# 2. loaders betaflight si edgetx pe CSV-uri sintetice mici
# 3. recorder: porneste containerul, trimite cadre UDP sintetice, verifica CSV-ul
set -euo pipefail
cd "$(dirname "$0")/.."
IMG=fpv-analytics
ok=0; fail=0
pass() { ok=$((ok+1)); echo "  [ok]   $1"; }
bad()  { fail=$((fail+1)); echo "  [FAIL] $1"; }

echo "=== 1. analyze pe samples"
out=$(docker run --rm "$IMG" python src/analyze.py samples/liftoff_sample.csv samples/generic_sample.csv --out /tmp/out 2>&1) || true
echo "$out" | sed 's/^/    /' | head -40
grep -q "format  *liftoff" <<< "$out" && pass "liftoff detectat" || bad "liftoff nedetectat"
grep -q "format  *generic" <<< "$out" && pass "generic detectat" || bad "generic nedetectat"
grep -q "throttle_pumping" <<< "$out" && pass "pompajul din sample e semnalat" || bad "pompaj nesemnalat"
grep -qE "lag stick->gyro (5|6|7)[0-9] ms" <<< "$out" && pass "lag stick->gyro ~60 ms estimat" || bad "lag gresit (asteptat ~60 ms)"
grep -q "json: /tmp/out/liftoff_sample.metrics.json" <<< "$out" && pass "JSON scris" || bad "JSON nescris"

echo "=== 2. dry-run (prompt) fara cheie"
out=$(docker run --rm -e PILOT_PROFIL="test" "$IMG" python src/analyze.py samples/generic_sample.csv --dry-run --out /tmp/out 2>&1) || true
grep -q "Sunt pilot FPV: test" <<< "$out" && pass "promptul contine profilul" || bad "prompt gresit"
grep -q '"flags"' <<< "$out" && pass "promptul contine metricile" || bad "prompt fara metrici"

echo "=== 3. loaders betaflight si edgetx (CSV sintetice)"
tmp=$(mktemp -d); chmod 755 "$tmp"
python3 - "$tmp" <<'PY'
import sys, math, os
d = sys.argv[1]
# Betaflight: antet cu spatii dupa virgula, asa cum exporta Blackbox Explorer
with open(os.path.join(d, "bf.csv"), "w") as f:
    f.write("loopIteration, time (us), rcCommand[0], rcCommand[1], rcCommand[2], rcCommand[3], setpoint[0], setpoint[1], setpoint[2], setpoint[3], gyroADC[0], gyroADC[1], gyroADC[2]\n")
    for i in range(4000):
        t = i / 1000
        r = 400 * math.sin(2 * math.pi * t / 2); thr = 1500 + 300 * math.sin(2 * math.pi * t / 3)
        f.write(f"{i}, {int(t*1e6)}, {r:.0f}, 0, 0, {thr:.0f}, {r*1.5:.0f}, 0, 0, {thr:.0f}, {r*1.5+30:.0f}, 2, -1\n")
# EdgeTX: log de pe SD
with open(os.path.join(d, "etx.csv"), "w") as f:
    f.write("Date,Time,RxBt(V),Rud,Ele,Thr,Ail,SA,SB,LSW,TxBat(V)\n")
    for i in range(300):
        s = i / 10
        f.write(f"2026-10-25,18:00:{int(s):02d}.{i % 10}00,15.9,{int(200*math.sin(s))},{int(300*math.cos(s))},{int(-200+600*math.sin(s/3))},{int(500*math.sin(s/2))},-1,0,0x0000000000000000,7.9\n")
PY
out=$(docker run --rm -v "$tmp:/d" "$IMG" python src/analyze.py /d/bf.csv /d/etx.csv --json --out /tmp/out 2>&1) || true
grep -q '"format": "betaflight"' <<< "$out" && pass "betaflight detectat" || bad "betaflight nedetectat"
grep -q '"tracking_error_degs": 30' <<< "$out" && pass "tracking error setpoint vs gyro = 30 deg/s" || bad "tracking error gresit"
grep -q '"format": "edgetx"' <<< "$out" && pass "edgetx detectat" || bad "edgetx nedetectat"
grep -q '"duration_s": 29.9' <<< "$out" && pass "edgetx durata din Date+Time" || bad "edgetx durata gresita"
rm -rf "$tmp"

echo "=== 4. recorder UDP"
logs=$(mktemp -d); chmod 777 "$logs"
cid=$(docker run -d --rm -p 19001:9001/udp -v "$logs:/logs" -e STREAM_FORMAT="Timestamp,Position,Gyro,Input,MotorRPM" "$IMG" python src/liftoff_recorder.py)
sleep 2
python3 - <<'PY'
import socket, struct, time, math
s = socket.socket(socket.AF_INET, socket.SOCK_DGRAM)
for i in range(600):
    t = i / 100
    frame = struct.pack("<f", t) + struct.pack("<3f", t, 1.5, 0.0) + struct.pack("<3f", 10.0, 500 * math.sin(t), 0.0)
    frame += struct.pack("<4f", 0.5, 0.0, 0.0, math.sin(t)) + struct.pack("<B4f", 4, 9000, 9100, 9200, 9300)
    s.sendto(frame, ("127.0.0.1", 19001))
    time.sleep(0.005)
s.sendto(b"\x00" * 7, ("127.0.0.1", 19001))   # cadru stricat, trebuie ignorat
PY
sleep 1
docker stop -t 5 "$cid" >/dev/null
f=$(ls "$logs"/liftoff_*.csv 2>/dev/null | head -1)
if [[ -n $f ]]; then
    n=$(($(wc -l < "$f") - 1))
    (( n >= 550 )) && pass "recorder a scris $n cadre (din 600 trimise)" || bad "recorder a scris doar $n cadre"
    head -1 "$f" | grep -q "t_recv,t_sim,pos_x,pos_y,pos_z,gyro_pitch,gyro_roll,gyro_yaw,in_throttle,in_yaw,in_pitch,in_roll,rpm_0" && pass "antet corect" || bad "antet gresit: $(head -1 "$f")"
    # LC_ALL=C: awk-ul din macOS citeste "0.5" ca 0 intr-un locale cu virgula zecimala
    [[ $(LC_ALL=C awk -F, 'NR==2 { if ($13 == "9000" && $9 == "0.5") print "ok" }' "$f") == ok ]] && pass "valorile decodate corect (rpm_0=9000, in_throttle=0.5)" || bad "valori gresite: $(sed -n 2p "$f")"
    out=$(docker run --rm -v "$logs:/logs" "$IMG" python src/analyze.py "/logs/$(basename "$f")" --out /tmp/out 2>&1) || true
    grep -q "format  *liftoff" <<< "$out" && pass "CSV-ul recorder-ului e analizabil" || bad "CSV-ul recorder-ului nu e analizabil: $out"
else
    bad "recorder nu a scris niciun fisier"
fi
rm -rf "$logs"
echo
echo "smoke: $ok ok, $fail esuate"
(( fail == 0 ))
