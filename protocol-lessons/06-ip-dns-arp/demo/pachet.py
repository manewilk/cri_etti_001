#!/usr/bin/env python3
"""Construieste un pachet layer cu layer si arata cum fiecare layer pune un plic
in jurul celui de deasupra (encapsulation). Nu trimite nimic pe retea.

    python3 pachet.py
"""
from scapy.all import IP, TCP, Ether, hexdump, raw

date = b"GET / HTTP/1.1\r\nHost: exemplu\r\n\r\n"          # layer-ul aplicatie (HTTP)
tcp = TCP(sport=40000, dport=80, flags="PA") / date         # + header TCP
ip = IP(src="172.18.0.2", dst="93.184.216.34", ttl=64) / tcp    # + header IP
frame = Ether(src="02:42:ac:12:00:02", dst="02:42:ac:12:00:01") / ip    # + header Ethernet

print("Cat adauga fiecare layer:")
print(f"  HTTP (datele tale)     {len(date):3d} octeti")
print(f"  + header TCP           {len(raw(tcp)) - len(date):3d} octeti -> {len(raw(tcp))}")
print(f"  + header IP            {len(raw(ip)) - len(raw(tcp)):3d} octeti -> {len(raw(ip))}")
print(f"  + header Ethernet      {len(raw(frame)) - len(raw(ip)):3d} octeti -> {len(raw(frame))}")
print()

print("Fiecare camp, cu numele lui:")
frame.show2()       # show2 calculeaza si campurile automate (lungimi, checksum-uri)

print("Aceiasi octeti, asa cum pleaca pe fir:")
hexdump(frame)
