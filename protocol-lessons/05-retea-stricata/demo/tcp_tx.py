#!/usr/bin/env python3
"""Emitator TCP: trimite N linii numerotate ("1/100\n", "2/100\n", ...) la portul 9003.

    python3 tcp_tx.py        -> 100 de linii
    python3 tcp_tx.py 500
"""
import socket
import sys
import time

n = int(sys.argv[1]) if len(sys.argv) > 1 else 100

start = time.time()
with socket.create_connection(("127.0.0.1", 9003)) as s:
    # Fara optiunea asta, TCP aduna liniile mici in pachete mai mari (algoritmul
    # Nagle). O oprim ca fiecare linie sa plece in pachetul ei, ca la UDP.
    s.setsockopt(socket.IPPROTO_TCP, socket.TCP_NODELAY, 1)
    for i in range(1, n + 1):
        s.sendall(f"{i}/{n}\n".encode())
        time.sleep(0.005)
print(f"TCP: trimise {n} linii in {time.time() - start:.2f} s")
