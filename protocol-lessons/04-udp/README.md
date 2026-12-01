# 04 - UDP: ce ramane daca renunti la garantii

Scop: sa scrii un server si un client UDP si sa vezi, prin contrast, ce facea
TCP pentru tine. 25 de minute.

```
HTTP      text cu reguli
TCP/UDP   cum ajung octetii         <-- esti aici (UDP)
IP        adresare si rutare
Link      Ethernet / Wi-Fi
```

## Concept

**TLDR:** UDP trimite **datagrame**: pachete independente, fara conexiune, fara
confirmare, fara retransmisie, fara ordine garantata. In schimb nu are
handshake, nu asteapta dupa nimeni si pastreaza granitele mesajelor.

**ELI10:** TCP era un apel telefonic. UDP e o carte postala: scrii adresa, o
arunci in cutie si pleci. Nu stii daca a ajuns. Daca trimiti trei, pot ajunge
in alta ordine sau doar doua. Dar nu astepti pe nimeni si fiecare carte
postala e intreaga: nu ajunge niciodata o jumatate.

**De ce conteaza:** cand o informatie veche nu mai valoreaza nimic, nu vrei sa
o retransmiti. Imaginea FPV de acum 200 ms e inutila: mai bine un cadru lipsa
decat toata imaginea intarziata. La fel vocea (apeluri), jocurile online, DNS.
Telemetria din Liftoff, pe care o inregistrati in `fpv-analytics`, vine tot pe UDP.

### TCP vs UDP

| | TCP | UDP |
|---|---|---|
| Conexiune | da: handshake, apoi inchidere | nu |
| Ajunge sigur? | da, sau afli ca s-a rupt | poate |
| In ordine? | da | nu neaparat |
| Granitele mesajelor | nu (lectia 02) | da: un `sendto` = un `recvfrom` |
| Antet | 20 de octeti | 8 octeti |
| Apeluri server | `socket, bind, listen, accept, recv` | `socket, bind, recvfrom` |

## Fa, nu citi

### 1. Client fara server

T2:

```bash
cd ~/protocol-lessons/04-udp/demo
python3 udp_client.py
```

```
am trimis 1 datagrame
niciun raspuns in 2 secunde (pierdut? server oprit? nu ai de unde sti)
```

Compara cu lectia 01: clientul TCP fara server primea imediat `Connection
refused`. Aici `sendto` **reuseste** desi nu asculta nimeni. Trimiterea nu
inseamna livrare.

### 2. Cu server

T1: `python3 udp_server.py`   T2:

```bash
python3 udp_client.py unu doi trei
```

Serverul afiseaza trei linii, cate una pentru fiecare datagrama: `unu`, `doi`,
`trei`. In lectia 02, cu TCP, `unu` si `doi` ajungeau lipite. UDP pastreaza
granitele: nu ai nevoie de framing.

Varianta C++: `make`, apoi `./bin/udp_server` si `./bin/udp_client`. Compara
`udp_server.cpp` cu `tcp_server.cpp` din lectia 01: au disparut `listen` si
`accept`, a aparut adresa expeditorului la `recvfrom`.

### 3. Mai multi clienti deodata

Cu serverul pornit, ruleaza clientul din T2 si T3 in acelasi timp. Merg
amandoi: serverul UDP nu "sta" cu un client anume, raspunde fiecarei datagrame
la adresa de unde a venit. La TCP, al doilea client astepta.

### 4. Vezi pachetele

T3:

```bash
sudo tcpdump -i lo -n "udp port 9001 or icmp"
```

Cu serverul pornit, un client: **doua pachete** (dus, intors). Fara handshake,
fara ACK, fara FIN. TCP avea nevoie de 10.

Opreste serverul si ruleaza clientul iar:

```
IP 127.0.0.1.58082 > 127.0.0.1.9001: UDP, length 5
IP 127.0.0.1 > 127.0.0.1: ICMP 127.0.0.1 udp port 9001 unreachable
```

Sistemul de operare a raspuns totusi, prin alt protocol (ICMP, protocolul de
mesaje de eroare al lui IP): "portul 9001 e inchis". Programul tau nu a aflat,
pentru ca nu a intrebat. E al treilea element dintr-un protocol, **ce faci la
eroare**, rezolvat de alt strat.

### 5. Strica ceva

- Trimite o datagrama mai mare decat bufferul serverului:
  `python3 udp_client.py $(python3 -c 'print("x"*2000)')`. Serverul face
  `recvfrom(1024)`: primeste primii 1024 de octeti, **restul se pierde definitiv**.
  La TCP ar fi venit la urmatorul `recv`.
- In `udp_client.py` sterge linia cu `settimeout` si ruleaza fara server.
  Programul sta la nesfarsit. Cu UDP, timeout-ul e treaba ta.

## Vezi in Wireshark

```bash
sudo tcpdump -i lo -w ~/work/04_udp.pcap "udp port 9001 or icmp"
```

Captureaza un client cu server si unul fara. Pe gazda:

- Deschide "User Datagram Protocol" la un pachet: 4 campuri (port sursa, port
  destinatie, lungime, suma de control). Atat e tot antetul UDP. Compara cu
  antetul TCP din captura lectiei 01: numere de secventa, ACK, fereastra, flag-uri.
- Pachetul ICMP contine in el inceputul datagramei care l-a provocat: asa stie
  sistemul carui program sa ii raporteze eroarea.

## Sarcina: udp_numarat

Scrie `udp_numarat.py` sau `udp_numarat.cpp`: un server UDP pe portul **9300**
care raspunde fiecarei datagrame cu `<n>:<continut>`, unde `n` e numarul de
ordine al datagramei de la pornirea serverului (1, 2, 3...), indiferent de la
ce client vine.

```
primeste "unu"   -> raspunde "1:unu"
primeste "doi"   -> raspunde "2:doi"
```

```bash
./test.sh
```

Ai adaugat un **numar de secventa**. In lectia urmatoare vezi la ce e bun.

## Intrebari de control

1. De ce un server UDP nu are nevoie de `accept`?
2. Clientul nu a primit raspuns. Numeste trei cauze posibile. Poate clientul sa le deosebeasca?
3. De ce DNS foloseste UDP pentru o intrebare scurta, dar `git clone` foloseste TCP?
4. Daca ai nevoie de livrare sigura peste UDP, ce ar trebui sa adaugi tu in aplicatie?
