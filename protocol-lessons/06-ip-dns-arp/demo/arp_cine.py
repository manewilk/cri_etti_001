#!/usr/bin/env python3
"""Intreaba prin ARP: "cine are adresa IP x? spune-mi adresa ta MAC".

Cere drepturi de root, pentru ca trimite un frame Ethernet construit de mana:

    sudo python3 arp_cine.py              -> intreaba de gateway (router-ul retelei tale)
    sudo python3 arp_cine.py 172.18.0.3   -> intreaba de alta adresa
"""
import sys

from scapy.all import ARP, Ether, conf, srp

tinta = sys.argv[1] if len(sys.argv) > 1 else conf.route.route("0.0.0.0")[2]
print(f"intreb pe toata lumea din retea: cine are {tinta}?")

# ff:ff:ff:ff:ff:ff = broadcast: frame-ul ajunge la toate masinile din reteaua locala
intrebare = Ether(dst="ff:ff:ff:ff:ff:ff") / ARP(pdst=tinta)
raspunsuri, _ = srp(intrebare, timeout=2, verbose=False)

if not raspunsuri:
    print("nimeni nu a raspuns (adresa nu e in reteaua locala sau masina e oprita)")
for _, raspuns in raspunsuri:
    print(f"{raspuns[ARP].psrc} este la adresa MAC {raspuns[ARP].hwsrc}")
