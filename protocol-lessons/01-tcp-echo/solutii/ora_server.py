#!/usr/bin/env python3
"""Server de ora, port 9100: trimite "HH:MM:SS\n" si inchide conexiunea."""
import socket
import time

srv = socket.socket(socket.AF_INET, socket.SOCK_STREAM)
srv.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEADDR, 1)
srv.bind(("0.0.0.0", 9100))
srv.listen()

while True:
    conn, _ = srv.accept()
    with conn:
        conn.sendall(time.strftime("%H:%M:%S\n").encode())
    # "with" inchide conexiunea: asa afla clientul ca mesajul s-a terminat
