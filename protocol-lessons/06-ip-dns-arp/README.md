# 06 - IP, DNS, ARP: cine gaseste pe cine

Scop: sa intelegi cum ajunge un pachet la masina potrivita si sa decodezi un
header IP octet cu octet. 40 de minute.

```
HTTP      text cu reguli
TCP/UDP   cum ajung octetii
IP        adresare si routing        <-- esti aici
Link      Ethernet / Wi-Fi          <-- si aici
```

## Concept

**TLDR:** trei protocoale raspund la trei intrebari, in ordine:
**DNS**: ce adresa IP are numele asta? **IP**: pe unde o iau spre adresa
asta? **ARP**: ce adresa fizica (MAC) are vecinul caruia ii dau pachetul?

**ELI10:** vrei sa trimiti un colet lui "Bunica". Intai cauti in agenda adresa
ei (DNS: nume -> adresa). Posta duce coletul din oras in oras, fiecare oficiu
stie doar incotro e urmatorul (IP: routing). In ultimul sat, postasul intreaba
in gura mare "care e casa cu numarul 12?" si cineva raspunde "eu!" (ARP).

**De ce conteaza:** "nu merge netul" inseamna mereu ca una din cele trei
intrebari nu primeste raspuns. Cine le stie verifica pe rand si gaseste
problema in 2 minute: `dig` (DNS), `ping` si `traceroute` (IP), `ip neigh` (ARP).
E primul lucru cerut la orice post de retelistica sau DevOps.

### Doua feluri de adrese

| | Adresa IP | Adresa MAC |
|---|---|---|
| Exemplu | `172.18.0.2` | `02:42:ac:12:00:02` |
| Layer | IP | Link (Ethernet, Wi-Fi) |
| Valabila | de la un capat la altul al drumului | doar pana la vecinul urmator |
| Se schimba pe drum? | nu | da, la fiecare router |

## Fa, nu citi

### 1. Cine sunt eu si pe unde ies

```bash
ip -br addr              # interfetele si adresele mele
ip route                 # "default via X" = router-ul prin care ies in lume (gateway)
cat /etc/resolv.conf     # pe cine intreb cand am un nume de rezolvat (serverul DNS)
```

Noteaza: adresa ta de pe `eth0`, adresa gateway-ului, serverul DNS.

### 2. DNS: din nume in adresa

```bash
dig +short example.com           # doar raspunsul
dig example.com                  # raspunsul intreg: intrebare, raspuns, cat a durat
```

T3: `sudo tcpdump -i eth0 -n port 53`, apoi `dig example.com` in T2. O
intrebare, un raspuns, pe **UDP** portul 53: DNS e un protocol request-response
peste UDP, exact ca serverul din lectia 04.

### 3. IP: drumul si TTL

```bash
ping -c 3 example.com
traceroute -n example.com
ping -c 1 -t 1 example.com       # TTL = 1: pachetul "moare" la primul router
```

**TTL** (time to live) e un camp din header-ul IP. Fiecare router il scade cu 1;
la 0 arunca pachetul si trimite inapoi un mesaj ICMP "time exceeded". Asa nu
se invart pachetele la nesfarsit intr-o bucla. `traceroute` foloseste trucul
asta: trimite pachete cu TTL 1, 2, 3... si noteaza cine raspunde la fiecare.

(Din container, `traceroute` arata de obicei doar primul salt si apoi `* * *`:
routerele de pe drum nu raspund. E normal.)

### 4. ARP: din adresa IP in adresa MAC

```bash
ip neigh                         # tabela: ce vecini cunosc si ce MAC au
cd ~/protocol-lessons/06-ip-dns-arp/demo
sudo python3 arp_cine.py         # intreaba de gateway
```

```
intreb pe toata lumea din retea: cine are 172.17.0.1?
172.17.0.1 este la adresa MAC d2:70:d5:66:0c:b9
```

T3: `sudo tcpdump -i eth0 -n -e arp`, apoi ruleaza iar scriptul. Intrebarea
pleaca la `ff:ff:ff:ff:ff:ff` (toata lumea); raspunsul vine doar de la cel vizat.

Cu doua containere (`docker compose run --rm shell` in alt terminal de pe
gazda): afla adresa celui de-al doilea cu `hostname -I` si intreaba de ea cu
`sudo python3 arp_cine.py ADRESA`. Apoi `ping` intre ele si `ip neigh`.

### 5. Un pachet, construit layer cu layer

```bash
python3 pachet.py
```

```
Cat adauga fiecare layer:
  HTTP (datele tale)      33 octeti
  + header TCP            20 octeti -> 53
  + header IP             20 octeti -> 73
  + header Ethernet       14 octeti -> 87
```

Asta e encapsulation din lectia 00, cu cifre: 54 de octeti de headere ca sa duci
33 de octeti de date. Mai jos scriptul afiseaza fiecare camp cu numele lui
(`ttl`, `sport`, `dport`, `flags`...) si apoi aceiasi 87 de octeti in hex,
asa cum pleaca pe fir. Gaseste in hex textul `GET /`.

Schimba in `pachet.py` `TCP` cu `UDP` (sterge `flags=`): cat are acum header-ul?

### Header-ul IPv4

Un header e o intelegere despre ce inseamna octetul de la fiecare pozitie:

```
octet  0      versiune (4 biti) + lungimea header-ului (4 biti)
octet  8      TTL
octet  9      protocolul de deasupra: 1 = ICMP, 6 = TCP, 17 = UDP
octet  12-15  adresa IP sursa
octet  16-19  adresa IP destinatie
```

## Vezi in Wireshark

```bash
sudo tcpdump -i eth0 -w ~/work/06_retea.pcap "icmp or arp or port 53"
# in alt terminal: ping -c 2 example.com ; sudo python3 demo/arp_cine.py
```

Pe gazda:

- Pachetul DNS: deschide "Domain Name System" -> Queries si Answers. Numele
  intrebat si adresa primita, camp cu camp.
- Pachetul ICMP: deschide "Internet Protocol Version 4" si gaseste `Time to
  Live`. Compara TTL la request (pleaca de la tine, 64) si la response (a trecut
  prin routere, e mai mic).
- Pachetul ARP: "Who has 172.17.0.1? Tell 172.17.0.2". Wireshark traduce
  campurile in propozitia pe care ar spune-o un om.

## Sarcina: ip_header

Scrie `ip_header.py` sau `ip_header.cpp`: primeste ca argument un header IPv4
(20 de octeti) scris in hexazecimal si afiseaza campurile, pe o linie:

```bash
python3 ip_header.py 450000281c46400040063c9bac1200025db8d822
# versiune=4 ttl=64 protocol=TCP sursa=172.18.0.2 destinatie=93.184.216.34
```

Protocolul se afiseaza ca `ICMP`, `TCP` sau `UDP` (sau numarul, pentru altele).

```bash
./test.sh
```

Indicii: doua cifre hex = un octet. In Python: `bytes.fromhex(...)`, apoi
indexare (`octeti[8]`) sau `struct.unpack`. In C++: `std::stoi(text, nullptr, 16)`
pentru fiecare pereche de cifre. Versiunea e in primii 4 biti: `octet >> 4`.

Tocmai ai scris bucata centrala din `tcpdump`. La fel se decodeaza orice
protocol binar, inclusiv cel din lectia 08.

## Intrebari de control

1. Tastezi `ping example.com`. In ce ordine intra in joc DNS, ARP si IP?
2. De ce are nevoie reteaua de doua adrese (IP si MAC) si nu de una singura?
3. Un pachet trece prin 5 routere. Ce se schimba in el la fiecare: adresa IP destinatie, adresa MAC destinatie, TTL?
4. Headerele TCP + IP + Ethernet au 54 de octeti. Pentru un mesaj de 1 octet, cat la suta din ce pleaca pe fir e informatie utila?
