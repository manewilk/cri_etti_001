# 05 - Retea stricata: UDP pierde, TCP repara

Scop: sa strici reteaua intentionat si sa masori ce face fiecare protocol.
Dupa lectia asta stii de ce exista amandoua. 35 de minute.

```
HTTP      text cu reguli
TCP/UDP   cum ajung octetii         <-- esti aici (amandoua, comparate)
IP        adresare si routing        <-- aici se pierd pachetele
Link      Ethernet / Wi-Fi
```

## Concept

**TLDR:** reteaua de dedesubt (IP) nu promite nimic: pachetele se pot pierde,
intarzia sau inversa. UDP iti da exact asta, neschimbat. TCP construieste
fiabilitate deasupra: numeroteaza octetii, cere ACK-uri, retransmite ce
lipseste. Platesti cu timp.

**ELI10:** dictezi o lista de 100 de numere prin statie, pe o linie cu
paraituri. Varianta UDP: le spui pe toate o data si pleci; celalalt a prins
80. Varianta TCP: dupa fiecare cateva numere celalalt zice "am pana la 37",
iar tu repeti de acolo. Ajung toate 100, dar dureaza mai mult.

**De ce conteaza:** pe o legatura radio (Wi-Fi aglomerat, 4G la marginea
acoperirii, legatura dronei) packet loss de 1-20% e normal, nu exceptii.
Alegerea TCP vs UDP e o alegere intre "tot, dar tarziu" si "repede, dar cu
goluri". Un inginer de telecomunicatii face alegerea asta la fiecare proiect.

## Fa, nu citi

### 1. Retea buna: linia de baza

T1:

```bash
cd ~/protocol-lessons/05-retea-stricata/demo
python3 udp_rx.py
```

T2: `python3 tcp_rx.py` (in acelasi folder)

T3:

```bash
python3 udp_tx.py        # 100 de datagrame numerotate
python3 tcp_tx.py        # 100 de linii numerotate
```

```
UDP: primite 100 din 100, pierdute 0
TCP: primite 100 din 100, pierdute 0, in 0.67 s
```

### 2. Strica reteaua

T3:

```bash
./retea.sh strica            # 20% packet loss, 50 ms delay
./retea.sh stare
python3 udp_tx.py
python3 tcp_tx.py
```

Rezultat tipic (cifrele difera la fiecare rulare, packet loss-ul e aleator):

```
UDP: primite 80 din 100, pierdute 20
     lipsesc: [1, 2, 23, 32, 38, 40, 41, ...]
TCP: primite 100 din 100, pierdute 0, in 0.89 s
```

Si mai rau:

```bash
./retea.sh strica 30 200     # 30% packet loss, 200 ms delay
```

```
UDP: primite 78 din 100, pierdute 22
TCP: primite 100 din 100, pierdute 0, in 2.58 s
```

| Retea | UDP ajunse | TCP ajunse | TCP durata |
|---|---|---|---|
| buna | 100 | 100 | 0.67 s |
| 20% packet loss, 50 ms delay | circa 80 | 100 | circa 0.9 s |
| 30% packet loss, 200 ms delay | circa 70-78 | 100 | circa 2.6 s |

UDP a pierdut exact cat a pierdut reteaua si nu a incetinit deloc. TCP nu a
pierdut nimic si a devenit de 4 ori mai lent. Niciunul nu e "mai bun".

**La final, neaparat:**

```bash
./retea.sh repara
```

Altfel toate lectiile urmatoare vor merge ciudat. (`retea.sh` foloseste
`tc netem`, unealta din Linux pentru simulat retele proaste. Citeste scriptul:
are 20 de linii.)

### 3. Cum a stiut receptorul UDP ce lipseste?

Deschide `udp_tx.py`: fiecare datagrama contine `"i/n"`, numarul ei si totalul.
E un **sequence number**, pus de noi in aplicatie. Fara el, receptorul ar fi
stiut doar ca a primit 80 de datagrame, nu si ca trebuiau 100 sau care lipsesc.
TCP are sequence number-ul in header (l-ai vazut in Wireshark la lectia 02) si
pe el se bazeaza tot mecanismul de reparare.

### 4. Pierderi fara tc

`udp_echo_pierde.py` e un server echo care ignora intentionat fiecare a doua
datagrama. Util cand vrei packet loss previzibil (de ex. in teste):

```bash
python3 udp_echo_pierde.py       # port 9004, raspunde doar la 1, 3, 5...
```

## Vezi in Wireshark

T3:

```bash
./retea.sh strica 20 50
sudo tcpdump -i lo -w ~/work/05_loss.pcap port 9003
# in alt terminal: python3 tcp_tx.py ; apoi Ctrl+C la tcpdump
./retea.sh repara
```

Pe gazda, pune filtrul `tcp.analysis.flags`. Raman doar pachetele cu probleme:

| Ce scrie Wireshark | Ce inseamna |
|---|---|
| `TCP Previous segment not captured` | a sosit un pachet, dar cel dinaintea lui lipseste |
| `TCP Dup ACK 11#1`, `#2`, `#3` | receptorul repeta: "inca astept octetul X". Asa cere retransmission |
| `TCP Out-Of-Order` / `TCP Retransmission` | bucata lipsa, trimisa din nou |

Urmareste un singur episod: un "Previous segment not captured", cateva "Dup
ACK", apoi pachetul retransmis, dupa care ACK-ul sare inainte. Acela e TCP
reparand o pierdere.

De ce apar asa putine "Retransmission": captura vede pachetele dupa ce `netem`
le-a aruncat, deci originalul pierdut nu apare. Wireshark vede doar golul si
pachetul care il umple.

Fara Wireshark: `tshark -r ~/work/05_loss.pcap -Y tcp.analysis.flags`.

## Sarcina: udp_ping

Scrie `udp_ping.py` sau `udp_ping.cpp`: un `ping` peste UDP.

```
udp_ping PORT [N]         (N implicit 10; serverul e pe 127.0.0.1)
```

- Trimite `N` datagrame, una dupa alta, catre un server echo. Fiecare contine
  un sequence number (de ex. `ping 7`).
- Dupa fiecare trimitere asteapta raspunsul cel mult **300 ms**. Daca nu vine,
  datagrama e pierduta. Mergi la urmatoarea.
- Ultima linie afisata trebuie sa fie exact: `trimise=N primite=M pierdute=K`.
- Optional, cate o linie pentru fiecare: `seq=7 rtt=0.21 ms` sau `seq=7 pierdut`.

```bash
python3 demo/udp_echo_pierde.py &      # server care pierde una din doua
python3 udp_ping.py 9004 10            # -> trimise=10 primite=5 pierdute=5
kill %1
./test.sh
```

Apoi incearca-l cu serverul echo din lectia 04 (port 9001) si `./demo/retea.sh strica`.

Indiciu: `settimeout(0.3)` in Python; `SO_RCVTIMEO` in C++ (vezi `udp_client.cpp`
din lectia 04). Verifica faptul ca raspunsul are numarul pe care l-ai trimis:
poate sosi tarziu raspunsul la un ping mai vechi.

Tocmai ai scris unealta cu care se masoara calitatea unei legaturi: packet loss
si timp dus-intors (RTT). Asta arata si ecranul radiocomenzii ca "LQ".

## Intrebari de control

1. De ce UDP nu a incetinit deloc cand reteaua s-a stricat?
2. De unde stie TCP ca un pachet s-a pierdut? (Doua moduri: uita-te la Dup ACK si gandeste-te ce se intampla daca se pierde ultimul pachet.)
3. Pentru fiecare, TCP sau UDP si de ce: imagine video FPV, descarcare de firmware pe drona, comenzile stick-urilor, un mesaj de chat.
4. Pe `lo`, cu 20% packet loss, de ce un dus-intors (ping) esueaza in circa 36% din cazuri si nu in 20%?
