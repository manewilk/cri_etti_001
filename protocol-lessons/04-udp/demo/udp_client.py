#!/usr/bin/env python3
"""Client UDP: trimite fiecare argument ca datagrama separata, apoi asteapta raspunsurile.

    python3 udp_client.py                -> trimite "salut"
    python3 udp_client.py unu doi trei   -> trei datagrame
"""
import socket
import sys

mesaje = sys.argv[1:] or ["salut"]

s = socket.socket(socket.AF_INET, socket.SOCK_DGRAM)
s.settimeout(2)                      # fara timeout, recvfrom ar astepta la nesfarsit

for m in mesaje:
    s.sendto(m.encode(), ("127.0.0.1", 9001))    # nu da eroare nici daca nu asculta nimeni
print(f"am trimis {len(mesaje)} datagrame")

for _ in mesaje:
    try:
        data, addr = s.recvfrom(1024)
        print("raspuns:", data)
    except socket.timeout:
        print("niciun raspuns in 2 secunde (pierdut? server oprit? nu ai de unde sti)")
        break
