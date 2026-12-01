#!/usr/bin/env python3
"""Client TCP: trimite un mesaj si afiseaza raspunsul.

    python3 tcp_client.py                 -> trimite "salut" la 127.0.0.1:9000
    python3 tcp_client.py "alt mesaj"
    python3 tcp_client.py "mesaj" 172.18.0.3
"""
import socket
import sys

mesaj = sys.argv[1] if len(sys.argv) > 1 else "salut"
host = sys.argv[2] if len(sys.argv) > 2 else "127.0.0.1"

with socket.create_connection((host, 9000)) as s:   # aici se face handshake-ul
    s.sendall(mesaj.encode())
    print("raspuns:", s.recv(1024))
# la iesirea din "with" socketul se inchide: pleaca FIN
