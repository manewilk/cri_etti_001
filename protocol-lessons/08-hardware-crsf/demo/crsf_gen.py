#!/usr/bin/env python3
"""Simuleaza ce iese pe firul UART dintr-un receptor ELRS: un byte stream cu
frame-uri CRSF bune, zgomot intre ele si un frame stricat pe drum.

Scrie octeti bruti la iesirea standard:

    python3 crsf_gen.py | od -A d -t x1          # vezi octetii
    python3 crsf_gen.py | python3 crsf_citeste.py
    python3 crsf_gen.py | ./bin/crsf_citeste
"""
import sys

from crsf import TIP_CANALE, TIP_LEGATURA, construieste_frame, impacheteaza_canale

# Canalele in ordinea AETR: roll, pitch, throttle, yaw, apoi 12 canale auxiliare
centru = [1500, 1500, 988, 1500] + [1500] * 12
viraj = [1800, 1400, 1650, 1500] + [1500] * 12

# Statistici de legatura: RSSI antena 1 si 2 (dBm, fara semn), LQ %, SNR,
# antena activa, mod RF, putere, apoi RSSI, LQ si SNR pe sensul invers
legatura = bytes([62, 70, 100, 8, 0, 4, 3, 58, 100, 7])

stricat = bytearray(construieste_frame(TIP_CANALE, impacheteaza_canale(viraj)))
stricat[7] ^= 0x10      # un singur bit rasturnat de zgomot, undeva in mijloc

stream = (
    b"\x00\x13\x37"                                              # zgomot la pornire
    + construieste_frame(TIP_CANALE, impacheteaza_canale(centru))
    + construieste_frame(TIP_LEGATURA, legatura)
    + b"\xff\xc8"                                                # zgomot care CONTINE octetul de sync
    + construieste_frame(TIP_CANALE, impacheteaza_canale(viraj))
    + bytes(stricat)                                             # frame cu un bit gresit
    + construieste_frame(TIP_CANALE, impacheteaza_canale(centru))
)
sys.stdout.buffer.write(stream)
