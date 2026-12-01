#!/usr/bin/env python3
"""Receptor TCP, port 9003: numara ce linii numerotate au ajuns si care lipsesc.

Porneste-l primul, apoi ruleaza tcp_tx.py.
"""
import socket
import time

srv = socket.socket(socket.AF_INET, socket.SOCK_STREAM)
srv.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEADDR, 1)
srv.bind(("0.0.0.0", 9003))
srv.listen()
print("astept conexiuni pe portul TCP 9003")

while True:
    conn, _ = srv.accept()
    start = time.time()
    with conn:
        tot = b""
        while data := conn.recv(4096):
            tot += data

    primite, total = [], 0
    for linie in tot.decode().splitlines():     # framing cu "\n", ca in lectia 02
        nr, total = linie.split("/")
        primite.append(int(nr))
    total = int(total)
    lipsa = sorted(set(range(1, total + 1)) - set(primite))
    durata = time.time() - start
    print(f"TCP: primite {len(primite)} din {total}, pierdute {len(lipsa)}, in {durata:.2f} s")
    if primite != sorted(primite):
        print("     au sosit in alta ordine decat au plecat")
