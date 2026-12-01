#!/usr/bin/env python3
"""Server pe portul 9200. Protocol: un mesaj = o linie terminata cu "\n".
Pentru fiecare linie raspunde "OK <numarul de octeti din linie>\n".
"""
import socket

srv = socket.socket(socket.AF_INET, socket.SOCK_STREAM)
srv.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEADDR, 1)
srv.bind(("0.0.0.0", 9200))
srv.listen()

while True:
    conn, _ = srv.accept()
    with conn:
        rest = b""                              # octeti primiti, inca neprocesati
        while data := conn.recv(1024):
            rest += data
            while b"\n" in rest:                # pot fi 0, 1 sau mai multe linii
                linie, rest = rest.split(b"\n", 1)
                conn.sendall(f"OK {len(linie)}\n".encode())
            # ce a ramas in "rest" e o linie incompleta: asteptam continuarea
