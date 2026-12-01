#!/usr/bin/env python3
"""Server TCP echo: trimite inapoi ce primeste, cu majuscule. Port 9000."""
import socket

srv = socket.socket(socket.AF_INET, socket.SOCK_STREAM)     # SOCK_STREAM = TCP
# Fara linia urmatoare, la repornire primesti "Address already in use".
srv.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEADDR, 1)
srv.bind(("0.0.0.0", 9000))     # "portul 9000 e al meu, pe toate interfetele"
srv.listen()                    # "accept conexiuni"
print("ascult pe portul 9000")

while True:
    conn, addr = srv.accept()   # se intoarce DUPA handshake-ul in 3 pasi
    print("client nou:", addr)
    with conn:
        while data := conn.recv(1024):    # b"" = clientul a inchis
            print("  primit:", data)
            conn.sendall(data.upper())
    print("client plecat:", addr)
