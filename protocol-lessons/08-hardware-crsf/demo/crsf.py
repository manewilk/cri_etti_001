"""CRSF (Crossfire): protocolul serial dintre receptorul ELRS si controlerul de zbor.

Un cadru pe fir:

    +--------+---------+------+--------------------+------+
    | sync   | lungime | tip  | continut           | CRC8 |
    | 0xC8   | 1 octet | 1 o. | lungime - 2 octeti | 1 o. |
    +--------+---------+------+--------------------+------+
               "lungime" numara tot ce urmeaza dupa ea: tip + continut + CRC
               CRC8 se calculeaza peste tip + continut

Aceleasi idei ca in lectia 02 (unde incepe si unde se termina un mesaj),
plus doua lucruri noi, necesare cand firul e zgomotos: un octet de
sincronizare si o suma de control.
"""

SYNC = 0xC8
TIP_LEGATURA = 0x14     # statistici de legatura radio: RSSI, calitate (LQ)
TIP_CANALE = 0x16       # pozitia stick-urilor: 16 canale x 11 biti


def crc8(date: bytes) -> int:
    """CRC-8 cu polinomul 0xD5 (varianta DVB-S2), cea folosita de CRSF."""
    crc = 0
    for octet in date:
        crc ^= octet
        for _ in range(8):
            crc = ((crc << 1) ^ 0xD5) & 0xFF if crc & 0x80 else (crc << 1) & 0xFF
    return crc


def construieste_cadru(tip: int, continut: bytes) -> bytes:
    corp = bytes([tip]) + continut
    return bytes([SYNC, len(corp) + 1]) + corp + bytes([crc8(corp)])


def us_la_crsf(us: int) -> int:
    """Microsecunde (988..2012, ca la servo) -> valoare CRSF pe 11 biti (172..1811)."""
    return (us - 880) * 8 // 5


def crsf_la_us(valoare: int) -> int:
    return (valoare * 5 + 4) // 8 + 880


def impacheteaza_canale(canale_us: list) -> bytes:
    """16 canale x 11 biti = 176 biti = 22 octeti, lipiti unul dupa altul, fara spatii goale.

    Canalul 1 ocupa bitii 0-10, canalul 2 bitii 11-21 si asa mai departe
    (bitul 0 = cel mai putin semnificativ bit din primul octet).
    """
    biti = 0
    for i, us in enumerate(canale_us):
        biti |= us_la_crsf(us) << (11 * i)
    return biti.to_bytes(22, "little")


def despacheteaza_canale(continut: bytes) -> list:
    biti = int.from_bytes(continut[:22], "little")
    return [crsf_la_us((biti >> (11 * i)) & 0x7FF) for i in range(16)]
