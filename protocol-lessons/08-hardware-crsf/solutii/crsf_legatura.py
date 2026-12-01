#!/usr/bin/env python3
"""Decodeaza UN cadru CRSF de statistici de legatura (tip 0x14), primit ca hex.

    python3 crsf_legatura.py c80c143e466408000403 3a6407 <crc>
    -> rssi=-62 lq=100 putere=3

Cod de iesire 1 si mesajul "cadru invalid: <motiv>" daca ceva nu se potriveste.
"""
import sys

SYNC = 0xC8
TIP_LEGATURA = 0x14


def crc8(date: bytes) -> int:
    crc = 0
    for octet in date:
        crc ^= octet
        for _ in range(8):
            crc = ((crc << 1) ^ 0xD5) & 0xFF if crc & 0x80 else (crc << 1) & 0xFF
    return crc


def invalid(motiv: str):
    print("cadru invalid:", motiv)
    sys.exit(1)


cadru = bytes.fromhex("".join(sys.argv[1:]))

if len(cadru) < 4 or cadru[0] != SYNC:
    invalid("sync")
lungime = cadru[1]
if len(cadru) != lungime + 2:
    invalid("lungime")
corp = cadru[2:-1]                      # tip + continut
if crc8(corp) != cadru[-1]:
    invalid("crc")
if corp[0] != TIP_LEGATURA:
    invalid("tip")

continut = corp[1:]
print(f"rssi=-{continut[0]} lq={continut[2]} putere={continut[6]}")
