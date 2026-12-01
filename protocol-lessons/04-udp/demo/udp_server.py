#!/usr/bin/env python3
"""Server UDP echo: trimite inapoi ce primeste, cu majuscule. Port 9001.

Compara cu tcp_server.py din lectia 01: nu exista listen, nu exista accept,
nu exista "conexiune". Un singur socket vorbeste cu toti clientii.
"""
import socket

s = socket.socket(socket.AF_INET, socket.SOCK_DGRAM)     # SOCK_DGRAM = UDP
s.bind(("0.0.0.0", 9001))
print("ascult pe portul UDP 9001")

while True:
    data, addr = s.recvfrom(1024)    # o datagrama intreaga + cine a trimis-o
    print(addr, data)
    s.sendto(data.upper(), addr)     # raspunsul pleaca la adresa expeditorului
