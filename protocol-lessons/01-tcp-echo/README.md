# 01 - TCP echo: cine duce textul

Scop: sa scrii un server si un client TCP si sa vezi in `tcpdump` cum incepe
si cum se termina o conexiune. 30 de minute.

```
HTTP      text cu reguli
TCP/UDP   cum ajung octetii         <-- esti aici (TCP)
IP        adresare si routing
Link      Ethernet / Wi-Fi
```

## Concept

**TLDR:** TCP iti da o **conexiune**: o teava cu doua capete prin care octetii
ajung toti, in ordine, fara duplicate. Pretul: un schimb de 3 pachete inainte
de primul octet (handshake) si ACK-uri (acknowledgments) pentru tot ce trimiti.

**ELI10:** TCP e un apel telefonic. Intai suni, celalalt raspunde "alo", zici
si tu "alo" (3 pasi), abia apoi vorbiti. Daca nu ai auzit ceva, ceri sa
repete. La final va luati la revedere amandoi.

**De ce conteaza:** HTTP, SSH, baze de date, e-mail, `git push`: toate merg
peste TCP. Cele 6 apeluri de mai jos sunt aceleasi in orice limbaj si pe orice
sistem de operare, din 1983 incoace.

### Cele 6 apeluri

| Server | Client | Ce face |
|---|---|---|
| `socket()` | `socket()` | cere sistemului de operare un capat de comunicare |
| `bind()` | | "portul 9000 e al meu" |
| `listen()` | | "accept conexiuni" |
| `accept()` | `connect()` | aici se intampla handshake-ul |
| `recv()` / `send()` | `send()` / `recv()` | octetii propriu-zisi |
| `close()` | `close()` | la revedere |

Un **port** e un numar (0-65535) care spune carui program de pe masina ii e
destinat pachetul. Adresa IP gaseste masina; portul gaseste programul.

## Fa, nu citi

### 1. Python, apoi acelasi lucru in C++

T1:

```bash
cd ~/protocol-lessons/01-tcp-echo/demo
python3 tcp_server.py
```

T2:

```bash
cd ~/protocol-lessons/01-tcp-echo/demo
python3 tcp_client.py
python3 tcp_client.py "merge"
```

Opreste serverul (Ctrl+C) si porneste varianta C++:

```bash
make
./bin/tcp_server
```

In T2 clientul Python merge neschimbat cu serverul C++, iar `./bin/tcp_client`
merge cu serverul Python. **Protocolul e intelegerea, nu limbajul.**

Deschide `tcp_server.py` si `tcp_server.cpp` unul langa altul: aceleasi
apeluri, in aceeasi ordine. Python doar ascunde detaliile.

### 2. Fara cod: nc

```bash
nc localhost 9000        # tasteaza ceva, Enter; iesi cu Ctrl+C
```

### 3. Vezi handshake-ul

T3:

```bash
sudo tcpdump -i lo -n port 9000
```

T2: `python3 tcp_client.py`. In T3 apar 10 linii. Cauta `Flags [...]`:

```
client > server  Flags [S]     SYN: "vreau sa vorbim"            \
server > client  Flags [S.]    SYN+ACK: "si eu, te-am auzit"      } handshake
client > server  Flags [.]     ACK: "te-am auzit si eu"          /
client > server  Flags [P.]  length 5     "salut"
server > client  Flags [.]   ack 6        "am primit pana la octetul 5"
server > client  Flags [P.]  length 5     "SALUT"
client > server  Flags [.]   ack 6
client > server  Flags [F.]    FIN: "eu am terminat"             \
server > client  Flags [F.]    FIN: "si eu"                       } inchidere
client > server  Flags [.]     ACK                               /
```

10 pachete ca sa schimbi 5 octeti dus si 5 intors. Asta e pretul garantiilor.

### 4. Strica ceva

| Ce faci | Ce se intampla | De ce |
|---|---|---|
| Rulezi clientul cu serverul oprit | `Connection refused` | sistemul raspunde cu RST: "nu asculta nimeni aici" |
| Pornesti serverul de doua ori | `Address already in use` | un port, un singur proprietar |
| Stergi linia cu `SO_REUSEADDR`; conectezi un `nc`, opresti serverul cu Ctrl+C cat `nc` e inca legat, repornesti imediat | `Address already in use` | sistemul tine portul rezervat circa un minut dupa ce serverul a inchis primul |
| Te conectezi cu `nc` din T2, apoi cu alt `nc` din T3 | al doilea nu primeste raspuns pana nu iese primul | serverul sta in bucla `recv` a primului client; `accept` nu mai e apelat |
| In `tcp_server.cpp` scrii `9000` in loc de `htons(9000)` | serverul asculta pe portul 10275 (`ss -tlnp`) | ordinea octetilor: vezi mai jos |

### Ordinea octetilor (de ce exista htons)

Numarul 9000 e `0x2328`, doi octeti. Procesorul tau il tine in memorie invers
(`28 23`, little-endian). Reteaua cere octetul mare primul (`23 28`,
big-endian, "network byte order"). `htons` = "host to network short" face
conversia. Python o face singur. Daca o uiti in C++, `0x2823` = 10275.

## Vezi in Wireshark

```bash
sudo tcpdump -i lo -w ~/work/01_tcp.pcap port 9000
```

Ruleaza un client, opreste captura, deschide fisierul pe gazda:

- Statistics -> Flow Graph: handshake-ul si inchiderea, desenate cu sageti.
- Clic pe primul pachet, deschide "Transmission Control Protocol": vezi
  `Flags: 0x002 (SYN)` cu fiecare bit explicat.

## Sarcina: ora_server

Scrie `ora_server.py` sau `ora_server.cpp` in folderul lectiei: un server TCP pe
portul **9100** care, la fiecare client conectat, trimite ora curenta in formatul
`HH:MM:SS` urmat de `\n` si **inchide conexiunea**. Trebuie sa serveasca oricati
clienti, unul dupa altul.

```bash
nc localhost 9100        # afiseaza de ex. 16:20:38 si iese singur
./test.sh
```

Indicii: porneste de la `tcp_server`; nu ai nevoie de `recv`. In Python:
`time.strftime("%H:%M:%S\n")`. In C++: `time`, `localtime`, `strftime`.

Acesta e un protocol adevarat (RFC 867, "Daytime", 1983). Observa cum afla
clientul ca mesajul s-a terminat: serverul inchide conexiunea.

## Intrebari de control

1. Ce apel face serverul si nu il face clientul? De ce clientul nu are nevoie de `bind`?
2. In captura, portul clientului e un numar mare, altul la fiecare rulare. Cine l-a ales?
3. `ack 6` dupa ce s-au trimis 5 octeti. De ce 6 si nu 5?
4. Cate pachete ar fi trebuit pentru 1000 de octeti in loc de 5? Incearca.
