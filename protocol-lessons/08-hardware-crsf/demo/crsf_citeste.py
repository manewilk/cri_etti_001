#!/usr/bin/env python3
"""Citeste un byte stream de la intrarea standard si scoate frame-urile CRSF valide.

    python3 crsf_gen.py | python3 crsf_citeste.py

Regula de resincronizare: cauta octetul de sync; daca lungimea sau CRC-ul nu
se potrivesc, arunca UN singur octet si cauta din nou. Asa nu pierzi frame-ul
bun care incepe imediat dupa zgomot.
"""
import sys

from crsf import SYNC, TIP_CANALE, TIP_LEGATURA, crc8, despacheteaza_canale

stream = sys.stdin.buffer.read()
poz = 0
bune = aruncati = 0

while poz < len(stream):
    if stream[poz] != SYNC:                       # nu e inceput de frame
        poz += 1
        aruncati += 1
        continue
    if poz + 2 > len(stream):
        break
    lungime = stream[poz + 1]
    if not 2 <= lungime <= 62:                  # lungime imposibila: sync fals
        poz += 1
        aruncati += 1
        continue
    if poz + 2 + lungime > len(stream):           # frame incomplet la sfarsitul stream-ului
        break

    corp = stream[poz + 2 : poz + 1 + lungime]    # type + payload
    crc_primit = stream[poz + 1 + lungime]
    if crc8(corp) != crc_primit:
        print(f"octet {poz:3d}: CRC gresit (calculat {crc8(corp):#04x}, primit {crc_primit:#04x}), arunc")
        poz += 1
        aruncati += 1
        continue

    tip, payload = corp[0], corp[1:]
    if tip == TIP_CANALE:
        roll, pitch, throttle, yaw = despacheteaza_canale(payload)[:4]
        print(f"octet {poz:3d}: canale    roll={roll} pitch={pitch} throttle={throttle} yaw={yaw}")
    elif tip == TIP_LEGATURA:
        print(f"octet {poz:3d}: legatura  rssi=-{payload[0]} dBm  lq={payload[2]}%")
    else:
        print(f"octet {poz:3d}: tip necunoscut {tip:#04x}")
    bune += 1
    poz += 2 + lungime                          # sari peste tot frame-ul

print(f"frame-uri bune: {bune}, octeti aruncati: {aruncati}")
