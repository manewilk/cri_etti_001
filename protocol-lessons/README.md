# PROTOCOL: de la HTTP in jos, pana la fir

3 sedinte, 9 lectii scurte. Pornim de la ce stim deja (HTTP in Python) si coboram
layer cu layer pana la octetii care ies pe un fir din radiocomanda dronei.

La fiecare pas facem acelasi lucru: **construim cu mana noastra, apoi ne uitam la pachete**.

```
HTTP      text cu reguli: "GET / HTTP/1.1\r\n..."             lectiile 00, 03
TCP/UDP   cum ajung octetii: stream sigur sau pachete separate   lectiile 01, 02, 04, 05
IP        adresare si routing intre masini                       lectia 06
Link      Ethernet / Wi-Fi: frame-uri intre vecini                  lectia 06
Fir       UART: biti unul dupa altul                            lectia 08
```

## De ce merita cursul

Un inginer ETTI lucreaza toata cariera cu protocoale. Cursul iti arata o
singura data, pe viu, tiparul care se repeta in toate. Ramai cu abilitatea de
a te uita la ce se trimite de fapt intre doua sisteme, in loc sa ghicesti.

- **Tiparul se repeta peste tot.** Header, length, checksum, sequence number,
  ACK si retransmission apar in TCP, in Wi-Fi, in 5G, in CAN, in Bluetooth si
  in CRSF-ul din drona. Cine le-a construit o data cu mana lui recunoaste
  piesele in orice protocol nou.
- **Da sens teoriei de la facultate.** Modelul OSI, TCP/IP si protocoalele
  seriale se predau mai ales pe slide-uri. Dupa curs, "layer" si
  "encapsulation" sunt lucruri pe care le-ai vazut in Wireshark, nu definitii
  de invatat.
- **Leaga software-ul de hardware.** Lectia 08 arata ca un frame pe un fir
  UART rezolva aceleasi probleme ca un pachet in retea. E granita pe care
  lucreaza un inginer de telecomunicatii sau embedded.
- **Porneste de la ceva al tau.** Drona, radioul ELRS si telemetria din
  Liftoff sunt exemplele, nu un caz abstract.

### Ce poti face dupa

| Abilitate | Unde o folosesti |
|---|---|
| Capturezi si citesti trafic cu `tcpdump` si Wireshark | laboratoare de retele, depanare, orice job de networking sau DevOps |
| Scrii un client si un server cu socket-uri, in Python si C++ | proiecte de facultate, IoT, firmware pentru ESP32 sau STM32 |
| Decodezi un protocol binar octet cu octet | senzori, GPS, module radio, telemetrie de drona |
| Alegi intre TCP si UDP cu argumente | orice proiect cu video, voce sau control in timp real |
| Depanezi "nu merge netul" pe rand: DNS, IP, ARP | zilnic, inclusiv acasa |
| Stii de ce nu crezi un camp venit din retea | cod C/C++ care nu cade la primul input ciudat |

Pe langa asta exersezi lucruri de care ai nevoie oricum: terminal Linux,
`make`, citit cod C++, lucru in Docker.

Pentru cine lucreaza deja in software (data engineering, DevOps), partea
direct utila e depanarea: timeouts, conexiuni resetate, TLS care nu se
valideaza, servicii care "merg local". Lectiile 02, 05 si 07 explica exact
cauzele din spatele acestor simptome.

### Ce nu este

- **Nu e un curs complet de retele.** Nu acopera subnetting, routing intre
  retele, NAT, VLAN-uri, Wi-Fi sau congestion control. E fundatia pe care
  acestea se invata mai usor.
- **Nu inlocuieste materia de la facultate** si nu pregateste singur pentru o
  certificare ca Network+ sau CCNA.
- **Serverele din lectii sunt didactice:** servesc un client o data si nu sunt
  de pus in productie.
- **Valoarea depinde de sarcini.** Daca doar citesti si rulezi demo-urile,
  ramai cu o impresie. Daca rezolvi sarcinile si strici lucrurile din tabelele
  "Strica ceva", ramai cu abilitatea.

Daca timpul e scurt, sedintele 1 si 2 dau cea mai mare parte din valoare.
Sedinta 3 (securitate si CRSF) e despre drona ta.

## Ce e un protocol (versiunea de tinut minte)

**TLDR:** un protocol e o intelegere intre doua parti despre trei lucruri:
**formatul** mesajelor, **ordinea** in care se trimit si **ce faci cand ceva merge prost**.

**ELI10:** cand suni pe cineva, ziceti amandoi "alo", vorbiti pe rand, iar daca
nu ai auzit zici "poftim?". Nimeni nu v-a obligat, dar fara regulile astea ati
vorbi unul peste altul. Calculatoarele nu ghicesc nimic, asa ca regulile lor
sunt scrise pana la ultimul octet.

**De ce conteaza:** tot ce foloseste un inginer ETTI e un protocol peste alt
protocol: Wi-Fi, 5G, Bluetooth, USB, I2C, CAN, legatura radio a dronei. Cine
intelege tiparul (header, length, checksum, ACK, retransmission)
invata orice protocol nou intr-o dupa-amiaza, pentru ca piesele se repeta.

## Vocabular

Termenii tehnici sunt in engleza, asa cum apar in documentatie, in Wireshark
si la interviuri. Explicatia e in romana.

| Termen | Ce inseamna |
|---|---|
| layer | un nivel din stiva de protocoale; fiecare rezolva o singura problema |
| encapsulation | fiecare layer pune mesajul celui de deasupra intr-un "plic" al lui |
| header | "plicul": campurile puse de un protocol in fata datelor |
| payload | datele transportate, ce ramane dupa ce scoti header-ul |
| request / response | cererea clientului si raspunsul serverului (HTTP) |
| body | continutul unui mesaj HTTP, dupa headere |
| status code | numarul din response: 200, 404, 500 |
| byte stream | sir de octeti fara granite intre mesaje (ce iti da TCP) |
| framing | regula prin care stii unde incepe si unde se termina un mesaj |
| delimiter | semn care desparte mesajele, de ex. `\n` |
| length prefix | lungimea mesajului, trimisa inaintea lui |
| frame | un mesaj complet la nivel de legatura: frame Ethernet, frame CRSF |
| datagram | un pachet UDP, independent de celelalte |
| handshake | schimbul de pachete care deschide o conexiune TCP |
| sequence number | numarul de ordine al datelor; asa se vede ce lipseste |
| ACK (acknowledgment) | confirmare: "am primit pana aici" |
| retransmission | retrimiterea a ceea ce s-a pierdut |
| packet loss | pachete care nu ajung; se masoara in procente |
| checksum | numar de control calculat din date; detecteaza stricaciuni |
| routing | alegerea drumului unui pachet, din router in router |
| port scanning | incercarea tuturor porturilor ca sa afli care sunt deschise |
| encryption | datele devin necitibile pentru cine nu are cheia |

"Octet" si "byte" inseamna acelasi lucru (8 biti). Lectiile folosesc "octet",
termenul din standardele de retea (RFC).

## Sedintele

| Sedinta | Lectia | Ce construiti | Timp |
|---|---|---|---|
| 1. De la HTTP la TCP | [00 Ce e un protocol + HTTP dezbracat](00-protocol-http/) | un request HTTP tastat de mana | 25 min |
| | [01 TCP echo](01-tcp-echo/) | server si client TCP; handshake-ul vazut in `tcpdump` | 30 min |
| | [02 Stream, nu mesaje](02-framing/) | propriul protocol de framing | 30 min |
| | [03 Server HTTP](03-http-server/) | ce facea framework-ul pentru voi, in 60 de linii de C++ | 25 min |
| 2. Mai jos: UDP, IP, Ethernet | [04 UDP](04-udp/) | server si client UDP; ce inseamna "fara garantii" | 25 min |
| | [05 Retea stricata](05-retea-stricata/) | 20% packet loss: UDP pierde, TCP repara | 35 min |
| | [06 IP, DNS, ARP](06-ip-dns-arp/) | un pachet construit layer cu layer; cine gaseste pe cine | 40 min |
| 3. Securitate si hardware | [07 Securitate](07-securitate/) | o parola prinsa din retea, apoi aceeasi parola prin TLS; port scanning cu `nmap` | 55 min |
| | [08 Hardware: UART si CRSF](08-hardware-crsf/) | decodarea frame-urilor trimise de receptorul ELRS al dronei | 55 min |

Fiecare sedinta: 1h45 - 1h50 impreuna. Sarcinile de la finalul lectiilor se pot
face si singur, intre sedinte (30-45 de minute fiecare).

Fiecare lectie are:

- `README.md` - **TLDR**, **ELI10**, **De ce conteaza**, apoi "Fa, nu citi": comenzi de rulat si de stricat;
- `demo/` - programe minimale, in **Python** (ca sa vezi ideea) si in **C++** (ca sa vezi ce e dedesubt);
- o **sarcina**, verificata automat de `./test.sh`. O poti rezolva in Python, in C++ sau in ambele;
- `solutii/` - solutii de referinta in ambele limbaje. Dupa ce ai incercat.

## Cum lucrezi

Totul ruleaza in containerul `etti-an1`, care are deja `g++`, `python3`,
`tcpdump`, `tshark`, `nc`, `scapy`, `nmap`, `openssl`. Lectiile apar la
`~/protocol-lessons`.

Ai nevoie de **doua terminale in acelasi container** (unul pentru server, unul
pentru client; uneori al treilea pentru `tcpdump`):

```bash
# Terminalul 1 (pe gazda, in folderul etti-an1)
docker compose run --rm --name lab shell

# Terminalul 2 si 3 (pe gazda)
docker exec -it lab bash
```

In lectii, `T1`, `T2`, `T3` inseamna aceste terminale.

Programele C++ se compileaza cu `make`, in folderul `demo/` al lectiei.
Executabilele apar in `demo/bin/`:

```bash
cd ~/protocol-lessons/01-tcp-echo/demo
make
./bin/tcp_server
```

Pentru fiecare lectie:

1. Citeste TLDR si ELI10 (2 minute).
2. Ruleaza tot ce e la "Fa, nu citi". Schimba ceva. Ruleaza iar.
3. Fa sarcina **in folderul lectiei** (`nume.py` sau `nume.cpp`).
4. `./test.sh` pana trece. Iti spune ce a asteptat si ce a primit.
5. Compara cu `solutii/`.

Progresul general: `./test_all.sh`.

## Wireshark: uita-te la pachete

`tcpdump` iti arata pachetele ca text, in terminal. Wireshark iti arata aceleasi
pachete cu fiecare camp din fiecare header, cu numele lui. Merita instalat pe
gazda (Windows: installer de pe wireshark.org; macOS: `brew install --cask wireshark`).

Fluxul de lucru e mereu acelasi: capturezi in container, deschizi pe gazda.

```bash
# in container: captura merge in ~/work, care e un folder de pe gazda
sudo tcpdump -i lo -w ~/work/captura.pcap port 9000
# ... rulezi experimentul, apoi Ctrl+C

# pe gazda: deschizi etti-an1/work/captura.pcap cu Wireshark
```

Nu e nevoie de `docker cp`: `~/work` e montat din `etti-an1/work`. Fisierele
`*.pcap` nu intra in git. Daca `tcpdump` zice "Permission denied", adauga `-Z root`.

Fara Wireshark, acelasi fisier se citeste in container cu `tshark -r ~/work/captura.pcap`.

Ce merita facut in Wireshark, de fiecare data:

| Unde | Ce vezi |
|---|---|
| Clic pe un pachet, panoul din mijloc | layerele, unul sub altul: Ethernet, IP, TCP, HTTP |
| Clic dreapta pe un pachet -> Follow -> TCP Stream | toata conversatia, reconstruita ca text |
| Statistics -> Flow Graph | cine a trimis ce, in ordine, desenat cu sageti |
| Filtrul `tcp.analysis.flags` | doar pachetele cu probleme: packet loss, duplicate ACK, retransmission |

## Mai departe (dupa cele 3 sedinte)

- **Mai multi clienti simultan.** Serverele de aici servesc un client o data.
  Pasul urmator: `threading` in Python, `poll`/`epoll` in C++, si un server de chat.
- **Un mini-TCP facut de voi.** Peste UDP, adaugati sequence number,
  ACK si retransmission la timeout. Testati-l cu `retea.sh strica`.
  E cel mai bun mod de a intelege de ce TCP e facut asa cum e.
- **QUIC si HTTP/3.** HTTP/3 ruleaza peste QUIC, adica peste UDP: fiabilitatea
  e reimplementata in aplicatie, exact ca in exercitiul de mai sus.
- **Citit:** *Beej's Guide to Network Programming* (gratuit, socket-uri C);
  Kurose & Ross, *Computer Networking: A Top-Down Approach* (aceeasi ordine ca aici);
  `man 7 tcp`, `man 7 udp`, `man 7 ip` chiar in container.

## De unde vin exemplele

Lectiile sunt inspirate din cursurile "Network Programming in C" si "Web Servers
and APIs in C++" (LinkedIn Learning), dar programele sunt rescrise de la zero,
minimale, in Python si C++. Materialele originale nu sunt in repo.
