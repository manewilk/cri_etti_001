#!/usr/bin/env python3
"""Server care arata CE primeste fiecare recv(). Port 9000.

Asteapta o secunda inainte sa citeasca, ca datele sa aiba timp sa se adune
in bufferul kernelului. Foloseste-l cu lipit_client.py si taiat_client.py.
"""
import socket
import time

srv = socket.socket(socket.AF_INET, socket.SOCK_STREAM)
srv.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEADDR, 1)
srv.bind(("0.0.0.0", 9000))
srv.listen()
print("ascult pe portul 9000")

while True:
    conn, _ = srv.accept()
    print("client nou")
    time.sleep(1)
    with conn:
        nr = 0
        while data := conn.recv(65536):
            nr += 1
            print(f"  recv #{nr}: {len(data):6d} octeti  {data[:20]!r}")
    print(f"client plecat dupa {nr} apeluri recv")
