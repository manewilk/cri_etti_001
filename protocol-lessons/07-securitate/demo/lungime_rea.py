#!/usr/bin/env python3
"""Un client rau-voitor pentru serverul cu framing din lectia 02 (port 9000).

Respecta formatul (4 octeti de lungime), dar minte: anunta un mesaj de
4 GB si nu trimite niciun octet din el. Un server care crede orbeste header-ul
ar incerca sa rezerve 4 GB de memorie sau ar astepta la nesfarsit.

Porneste intai framing_server (.py sau C++) din ../../02-framing/demo.
"""
import socket
import struct

s = socket.create_connection(("127.0.0.1", 9000))
s.sendall(struct.pack("!I", 0xFFFFFFFF))        # "urmeaza 4294967295 octeti"
print("am anuntat un mesaj de 4 GB si nu trimit nimic")

s.settimeout(3)
try:
    if s.recv(1024) == b"":
        print("serverul a inchis conexiunea: a verificat lungimea. Corect.")
except socket.timeout:
    print("serverul inca asteapta 4 GB de la mine: e vulnerabil.")
