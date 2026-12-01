#!/usr/bin/env python3
"""Construieste un pachet strat cu strat si arata cum fiecare strat pune un plic
in jurul celui de deasupra (incapsulare). Nu trimite nimic pe retea.

    python3 pachet.py
"""
from scapy.all import IP, TCP, Ether, hexdump, raw

date = b"GET / HTTP/1.1\r\nHost: exemplu\r\n\r\n"          # stratul aplicatie (HTTP)
tcp = TCP(sport=40000, dport=80, flags="PA") / date         # + antet TCP
ip = IP(src="172.18.0.2", dst="93.184.216.34", ttl=64) / tcp    # + antet IP
cadru = Ether(src="02:42:ac:12:00:02", dst="02:42:ac:12:00:01") / ip    # + antet Ethernet

print("Cat adauga fiecare strat:")
print(f"  HTTP (datele tale)     {len(date):3d} octeti")
print(f"  + antet TCP            {len(raw(tcp)) - len(date):3d} octeti -> {len(raw(tcp))}")
print(f"  + antet IP             {len(raw(ip)) - len(raw(tcp)):3d} octeti -> {len(raw(ip))}")
print(f"  + antet Ethernet       {len(raw(cadru)) - len(raw(ip)):3d} octeti -> {len(raw(cadru))}")
print()

print("Fiecare camp, cu numele lui:")
cadru.show2()       # show2 calculeaza si campurile automate (lungimi, sume de control)

print("Aceiasi octeti, asa cum pleaca pe fir:")
hexdump(cadru)
