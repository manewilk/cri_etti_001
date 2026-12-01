#!/usr/bin/env python3
"""Decodeaza UN frame CRSF de statistici de legatura (tip 0x14), primit ca hex.

    python3 crsf_legatura.py c80c143e466408000403 3a6407 <crc>
    -> rssi=-62 lq=100 putere=3

Cod de iesire 1 si mesajul "frame invalid: <motiv>" daca ceva nu se potriveste.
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
    print("frame invalid:", motiv)
    sys.exit(1)


frame = bytes.fromhex("".join(sys.argv[1:]))

if len(frame) < 4 or frame[0] != SYNC:
    invalid("sync")
lungime = frame[1]
if len(frame) != lungime + 2:
    invalid("length")
corp = frame[2:-1]                      # type + payload
if crc8(corp) != frame[-1]:
    invalid("crc")
if corp[0] != TIP_LEGATURA:
    invalid("type")

payload = corp[1:]
print(f"rssi=-{payload[0]} lq={payload[2]} putere={payload[6]}")
