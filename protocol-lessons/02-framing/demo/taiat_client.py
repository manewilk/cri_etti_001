#!/usr/bin/env python3
"""Trimite UN mesaj mare cu un singur apel send. Cate recv vede serverul?"""
import socket

mesaj = b"x" * 300_000
with socket.create_connection(("127.0.0.1", 9000)) as s:
    s.sendall(mesaj)
print(f"am trimis 1 mesaj de {len(mesaj)} octeti")
