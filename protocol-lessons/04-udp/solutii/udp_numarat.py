#!/usr/bin/env python3
"""Server UDP pe portul 9300: raspunde la fiecare datagrama cu "<n>:<continut>",
unde n e numarul de ordine al datagramei (1, 2, 3...) de la pornirea serverului.
"""
import socket

s = socket.socket(socket.AF_INET, socket.SOCK_DGRAM)
s.bind(("0.0.0.0", 9300))

n = 0
while True:
    data, addr = s.recvfrom(1024)
    n += 1
    s.sendto(f"{n}:".encode() + data, addr)
