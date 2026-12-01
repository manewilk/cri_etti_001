#!/usr/bin/env python3
"""Server UDP echo care "pierde" intentionat fiecare a doua datagrama. Port 9004.

Pierdere determinista, fara tc: raspunde la datagramele 1, 3, 5... si le
ignora pe 2, 4, 6... Bun pentru testat un client care trebuie sa se descurce
cu pierderi (sarcina udp_ping).

    python3 udp_echo_pierde.py        -> pierde una din doua
    python3 udp_echo_pierde.py 0      -> nu pierde nimic
"""
import socket
import sys

pierde = (sys.argv[1] if len(sys.argv) > 1 else "1") != "0"

s = socket.socket(socket.AF_INET, socket.SOCK_DGRAM)
s.bind(("0.0.0.0", 9004))
print("ascult pe portul UDP 9004,", "pierd una din doua" if pierde else "fara pierderi")

nr = 0
while True:
    data, addr = s.recvfrom(1024)
    nr += 1
    if pierde and nr % 2 == 0:
        continue
    s.sendto(data, addr)
