#!/usr/bin/env python3
"""Trimite DOUA mesaje cu doua apeluri send. Cate recv vede serverul?"""
import socket

with socket.create_connection(("127.0.0.1", 9000)) as s:
    s.sendall(b"unu")
    s.sendall(b"doi")
print("am trimis 2 mesaje: b'unu' si b'doi'")
