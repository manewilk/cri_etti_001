#!/usr/bin/env python3
"""Emitator UDP: trimite N datagrame numerotate ("1/100", "2/100", ...) la portul 9002.

    python3 udp_tx.py        -> 100 de datagrame
    python3 udp_tx.py 500
"""
import socket
import sys
import time

n = int(sys.argv[1]) if len(sys.argv) > 1 else 100

s = socket.socket(socket.AF_INET, socket.SOCK_DGRAM)
start = time.time()
for i in range(1, n + 1):
    s.sendto(f"{i}/{n}".encode(), ("127.0.0.1", 9002))
    time.sleep(0.005)
print(f"UDP: trimise {n} datagrame in {time.time() - start:.2f} s (habar n-am cate au ajuns)")
