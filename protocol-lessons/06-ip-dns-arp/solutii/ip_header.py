#!/usr/bin/env python3
"""Decodeaza un header IPv4 (20 de octeti) primit ca text hexazecimal.

    python3 ip_header.py 450000281c46400040063c9bac1200025db8d822
    -> versiune=4 ttl=64 protocol=TCP sursa=172.18.0.2 destinatie=93.184.216.34
"""
import struct
import sys

octeti = bytes.fromhex(sys.argv[1])

# "!" = network order (big-endian). B = 1 octet, H = 2 octeti, 4s = 4 octeti bruti.
(versiune_ihl, _tos, _lungime, _id, _flags_frag,
 ttl, protocol, _suma, sursa, destinatie) = struct.unpack("!BBHHHBBH4s4s", octeti[:20])

versiune = versiune_ihl >> 4            # primii 4 biti din primul octet
nume = {1: "ICMP", 6: "TCP", 17: "UDP"}.get(protocol, str(protocol))


def ip_text(patru_octeti: bytes) -> str:
    return ".".join(str(o) for o in patru_octeti)


print(f"versiune={versiune} ttl={ttl} protocol={nume} "
      f"sursa={ip_text(sursa)} destinatie={ip_text(destinatie)}")
