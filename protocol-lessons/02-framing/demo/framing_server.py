#!/usr/bin/env python3
"""Server echo cu framing: raspunde la fiecare MESAJ, nu la fiecare recv. Port 9000."""
import socket

from framing import primeste_mesaj, trimite_mesaj

srv = socket.socket(socket.AF_INET, socket.SOCK_STREAM)
srv.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEADDR, 1)
srv.bind(("0.0.0.0", 9000))
srv.listen()
print("ascult pe portul 9000")

while True:
    conn, _ = srv.accept()
    print("client nou")
    with conn:
        try:
            while (mesaj := primeste_mesaj(conn)) is not None:
                print(f"  mesaj de {len(mesaj)} octeti: {mesaj[:20]!r}")
                trimite_mesaj(conn, mesaj.upper())
        except ValueError as e:
            print("  refuzat:", e)      # inchidem conexiunea, serverul merge mai departe
    print("client plecat")
