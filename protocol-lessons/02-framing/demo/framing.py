"""Protocolul nostru de framing peste TCP.

Un mesaj pe fir arata asa:

    +-----------------------+--------------------+
    | length: 4 octeti      | payload: N octeti  |
    | intreg fara semn,     |                    |
    | big-endian (network)  |                    |
    +-----------------------+--------------------+

Exemplu: mesajul b"unu" pleaca drept  00 00 00 03 75 6e 75
"""
import struct

LUNGIME_MAXIMA = 1_000_000      # vezi lectia 07: nu crede orbeste ce scrie in header


def trimite_mesaj(sock, payload: bytes):
    header = struct.pack("!I", len(payload))    # "!" = network order, "I" = 4 octeti
    sock.sendall(header + payload)


def primeste_exact(sock, n: int) -> bytes:
    """Citeste exact n octeti, oricate recv ar fi nevoie. b"" = conexiune inchisa."""
    date = b""
    while len(date) < n:
        bucata = sock.recv(n - len(date))
        if not bucata:
            return b""
        date += bucata
    return date


def primeste_mesaj(sock):
    """Intoarce payload-ul unui mesaj sau None cand celalalt a inchis."""
    header = primeste_exact(sock, 4)
    if not header:
        return None
    (lungime,) = struct.unpack("!I", header)
    if lungime > LUNGIME_MAXIMA:
        raise ValueError(f"mesaj prea mare: {lungime} octeti")
    if lungime == 0:
        return b""
    return primeste_exact(sock, lungime) or None
