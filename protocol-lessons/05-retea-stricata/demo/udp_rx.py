#!/usr/bin/env python3
"""Receptor UDP, port 9002: numara ce datagrame numerotate au ajuns si care lipsesc.

Porneste-l primul, apoi ruleaza udp_tx.py. Raporteaza dupa 2 secunde de liniste.
"""
import socket

s = socket.socket(socket.AF_INET, socket.SOCK_DGRAM)
s.bind(("0.0.0.0", 9002))
print("astept datagrame pe portul UDP 9002")

while True:
    s.settimeout(None)
    primite = []
    data, _ = s.recvfrom(1024)              # asteapta prima datagrama
    s.settimeout(2)
    try:
        while True:
            nr, total = data.decode().split("/")
            primite.append(int(nr))
            data, _ = s.recvfrom(1024)
    except socket.timeout:
        pass

    total = int(total)
    lipsa = sorted(set(range(1, total + 1)) - set(primite))
    print(f"UDP: primite {len(primite)} din {total}, pierdute {len(lipsa)}")
    if lipsa:
        print("     lipsesc:", lipsa)
    if primite != sorted(primite):
        print("     au sosit in alta ordine decat au plecat")
