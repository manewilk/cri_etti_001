#!/usr/bin/env python3
"""ping peste UDP: trimite N datagrame la un server echo si numara raspunsurile.

    python3 udp_ping.py PORT [N]      (implicit N = 10, host 127.0.0.1)

Fiecare datagrama poarta un numar de secventa. Un raspuns conteaza doar daca
are numarul pe care tocmai l-am trimis; daca nu vine in 300 ms, e pierdut.
Ultima linie afisata: trimise=N primite=M pierdute=K
"""
import socket
import sys
import time

port = int(sys.argv[1])
n = int(sys.argv[2]) if len(sys.argv) > 2 else 10

s = socket.socket(socket.AF_INET, socket.SOCK_DGRAM)
primite = 0

for i in range(1, n + 1):
    mesaj = f"ping {i}".encode()
    start = time.time()
    s.sendto(mesaj, ("127.0.0.1", port))
    s.settimeout(0.3)
    try:
        while True:
            data, _ = s.recvfrom(1024)
            if data == mesaj:               # ignora raspunsuri intarziate la ping-uri vechi
                break
        rtt_ms = (time.time() - start) * 1000
        primite += 1
        print(f"seq={i} rtt={rtt_ms:.2f} ms")
    except socket.timeout:
        print(f"seq={i} pierdut")

print(f"trimise={n} primite={primite} pierdute={n - primite}")
