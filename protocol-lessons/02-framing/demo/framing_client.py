#!/usr/bin/env python3
"""Trimite 3 mesaje cu framing (doua scurte, unul mare) si primeste 3 raspunsuri."""
import socket

from framing import primeste_mesaj, trimite_mesaj

with socket.create_connection(("127.0.0.1", 9000)) as s:
    # Toate trei pleaca inainte sa citim vreun raspuns.
    trimite_mesaj(s, b"unu")
    trimite_mesaj(s, b"doi")
    trimite_mesaj(s, b"x" * 300_000)

    for _ in range(3):
        raspuns = primeste_mesaj(s)
        print(f"raspuns de {len(raspuns)} octeti: {raspuns[:20]!r}")
