#!/usr/bin/env python3
"""Client HTTP scris direct peste un socket TCP: fara requests, fara urllib.

    python3 http_client.py                      -> GET / de la localhost:8080
    python3 http_client.py /altceva
    python3 http_client.py / example.com 80     (cere internet)
"""
import socket
import sys

path = sys.argv[1] if len(sys.argv) > 1 else "/"
host = sys.argv[2] if len(sys.argv) > 2 else "localhost"
port = int(sys.argv[3]) if len(sys.argv) > 3 else 8080

request = (
    f"GET {path} HTTP/1.1\r\n"
    f"Host: {host}\r\n"
    "Connection: close\r\n"
    "\r\n"                      # linia goala = "am terminat headerele"
)
print(">>> trimit:")
print(request)

with socket.create_connection((host, port)) as s:
    s.sendall(request.encode())
    response = b""
    while bucata := s.recv(4096):       # citim pana inchide serverul
        response += bucata

print("<<< primesc:")
print(response.decode(errors="replace")[:600])
