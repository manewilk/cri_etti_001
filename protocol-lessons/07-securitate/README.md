# 07 - Securitate: cine mai asculta si cine minte

Scop: sa prinzi o parola din retea cu `tcpdump`, sa repari cu TLS si sa vezi
de ce un protocol nu are voie sa creada ce i se trimite. 55 de minute.

```
HTTP      text cu reguli
  TLS     tunel criptat             <-- esti aici: un layer nou, intre HTTP si TCP
TCP/UDP   cum ajung octetii
IP        adresare si routing
Link      Ethernet / Wi-Fi
```

## Concept

**TLDR:** TCP, UDP, IP si HTTP nu ascund nimic si nu verifica pe nimeni: oricine
de pe drum poate **citi**, **modifica** sau **se poate da drept** celalalt.
Securitatea se adauga ca layer separat (TLS), iar protocolul tau trebuie sa
trateze orice primeste ca posibil ostil.

**ELI10:** tot ce am trimis pana acum erau carti postale: postasul, vecinul,
oricine le poate citi. TLS e un plic sigilat, plus un buletin aratat la
inceput ca sa stii ca vorbesti cu cine crezi. Iar "nu crede ce primesti"
inseamna: daca pe colet scrie "contine 1 kg" si tu ai adus un camion ca asa
scria, ai fost pacalit.

**De ce conteaza:** protocoalele de pana acum au fost gandite cand reteaua
insemna cateva universitati care se cunosteau intre ele. Azi, orice port
deschis pe internet e scanat in cateva minute. Aproape toate vulnerabilitatile
celebre sunt un protocol care a crezut un camp din header (Heartbleed: o
lungime mincinoasa, exact ca la pasul 4 de mai jos).

### Cele trei intrebari de securitate

| Intrebare | Numele | Ce o rezolva in TLS |
|---|---|---|
| Poate citi altcineva? | confidentiality | encryption |
| Poate modifica cineva pe drum? | integrity | cod de autentificare (MAC) pe fiecare bucata |
| Vorbesc cu cine cred? | authenticity | certificate |

## Fa, nu citi

### 1. Prinde o parola

T1:

```bash
cd ~/protocol-lessons/07-securitate/demo
python3 login_server.py
```

T3 (atacatorul; in realitate ar fi oricine de pe acelasi Wi-Fi sau de pe drum):

```bash
sudo tcpdump -i lo -A -l port 9500 | grep --line-buffered LOGIN
```

T2 (utilizatorul):

```bash
cd ~/protocol-lessons/07-securitate/demo
python3 login_client.py
```

In T3 apare:

```
LOGIN cristi drona123
```

Atat a fost. Nicio "spargere": parola era scrisa pe o carte postala. La fel
arata HTTP (fara S), FTP, Telnet si orice protocol scris ca in lectiile 01-04.

### 2. Acelasi protocol, in tunel TLS

T1: opreste serverul, apoi:

```bash
./fa_certificat.sh
python3 login_server.py tls
```

T3: `sudo tcpdump -i lo -A -l port 9501`

T2: `python3 login_client.py tls`

```
tunel TLS: TLSv1.3 TLS_AES_256_GCM_SHA384
raspuns: OK
```

In T3 vezi pachete, dar continutul e zgomot. `LOGIN` nu apare nicaieri.
Protocolul nostru de login **nu s-a schimbat deloc**: aceeasi linie de text.
S-a adaugat doar un layer sub el. Deschide `login_server.py`: diferenta e o
singura linie, `context.wrap_socket(conn)`. Asta e puterea layerelor, si
exact asa devine HTTP -> HTTPS.

### 3. Certificatul: cu cine vorbesc?

Criptarea singura nu ajunge: poti avea un tunel perfect criptat cu atacatorul.

```bash
openssl s_client -connect localhost:9501 -CAfile cert.pem < /dev/null | grep -E "Verify|subject"
openssl s_client -connect localhost:9501 < /dev/null 2>&1 | grep Verify
```

Prima comanda: `Verify return code: 0 (ok)`. A doua, fara `cert.pem`:
`self-signed certificate`. Clientul nu are de ce sa creada un certificat pe
care nu il cunoaste.

Strica: in `login_client.py` schimba `server_hostname="localhost"` in
`"banca.ro"`. Clientul refuza conexiunea **inainte** sa trimita parola:
certificatul e pentru alt nume.

In browser, lacatul inseamna exact aceste verificari, facute cu o lista de
autoritati de incredere care vine cu sistemul de operare.

### 4. Nu crede ce scrie in header

In lectia 02, protocolul nostru incepea cu 4 octeti de lungime. Ce se
intampla daca un client minte?

T1:

```bash
cd ~/protocol-lessons/02-framing/demo
python3 framing_server.py          # sau ./bin/framing_server
```

T2:

```bash
python3 ~/protocol-lessons/07-securitate/demo/lungime_rea.py
```

```
am anuntat un mesaj de 4 GB si nu trimit nimic
serverul a inchis conexiunea: a verificat lungimea. Corect.
```

Serverul a rezistat datorita unei singure verificari. In `framing.py`, schimba
`LUNGIME_MAXIMA` in `10**12` si ruleaza iar: acum serverul asteapta la
nesfarsit 4 GB care nu vin, si pentru ca serveste un singur client o data,
nimeni altcineva nu mai poate intra. Un singur pachet de 4 octeti l-a scos din
functiune. (Pune valoarea la loc.)

Regula: **orice camp venit din retea e o afirmatie, nu un fapt.** Lungimi,
indecsi, nume de fisiere: toate se verifica inainte de folosire. In C++
miza e mai mare decat in Python: o lungime crezuta orbeste inseamna scris in
afara bufferului.

### 5. nmap: ce vede un atacator din afara

`nmap` e unealta standard de port scanning. Raspunde la intrebarile pe care si le
pune oricine inainte de un atac: ce masini exista, ce porturi au deschise, ce
ruleaza pe ele. Administratorii o folosesc pentru acelasi lucru, pe propria retea.

Scaneaza doar masini care sunt ale tale. Scanarea retelelor altora e, in
multe locuri, ilegala.

#### 5a. Ce porturi sunt deschise (`-sT`)

Porneste trei servere, fiecare in terminalul lui (sau cu `&` la final):

```bash
python3 ~/protocol-lessons/00-protocol-http/demo/app_http.py      # 8080
python3 ~/protocol-lessons/01-tcp-echo/demo/tcp_server.py         # 9000
python3 ~/protocol-lessons/07-securitate/demo/login_server.py     # 9500
```

Apoi compara ce stii tu cu ce vede un strain:

```bash
ss -tlnp                                 # ce stii tu ca ai deschis
nmap -sT -p 8000-9600 127.0.0.1          # ce vede oricine din retea
```

```
PORT     STATE SERVICE
8080/tcp open  http-proxy
9000/tcp open  cslistener
9500/tcp open  ismserver
```

`-sT` incearca un `connect()` pe fiecare port: daca handshake-ul din lectia 01
reuseste, portul e deschis; daca vine RST, e inchis. Coloana SERVICE e doar o
ghicitoare dupa numarul portului, dintr-un tabel: nmap nu a intrebat nimic.

Fiecare port deschis e o usa. Regula: deschide doar ce trebuie si asculta pe
`127.0.0.1` in loc de `0.0.0.0` cand serviciul e doar pentru masina ta.

#### 5b. Scanarea ti-a oprit un server

Ruleaza din nou `ss -tlnp`. Portul 9000 a disparut. In terminalul lui
`tcp_server.py`:

```
ConnectionResetError: [Errno 104] Connection reset by peer
```

`nmap` s-a conectat si a rupt imediat conexiunea cu RST, fara FIN. `recv` a
ridicat o exceptie pe care serverul nostru nu o trata, si programul a murit.
Nimeni nu a "atacat" nimic: o simpla scanare a oprit serviciul.

Repara in `tcp_server.py` (3 linii):

```python
    with conn:
        try:
            while data := conn.recv(1024):
                print("  primit:", data)
                conn.sendall(data.upper())
        except ConnectionResetError:
            print("  clientul a rupt conexiunea")
```

Porneste varianta C++ (`./bin/tcp_server` din lectia 01) si scaneaz-o: ea
rezista. Acolo `recv` intoarce -1, iar bucla `while (... > 0)` se opreste
singura. E acelasi principiu ca la pasul 4: celalalt capat poate face orice,
oricand, inclusiv sa plece fara sa salute.

#### 5c. SYN scan, "pe jumatate" (`-sS`)

T3: `sudo tcpdump -i lo -n port 9000`   T2:

```bash
nmap -sT -p 9000 127.0.0.1               # varianta de mai sus
sudo nmap -sS -p 9000 127.0.0.1          # SYN scan
```

Compara in `tcpdump`:

```
-sT:   [S]  [S.]  [.]  [R.]     handshake complet, apoi rupe
-sS:   [S]  [S.]  [R]           raspunde cu RST in loc de ACK
```

La `-sS`, handshake-ul nu se termina niciodata. Scannerul a aflat ce voia
(a venit SYN+ACK, deci portul e deschis), dar `accept()` din server nu s-a
intors: programul tau **nici nu afla ca a fost scanat**, nu apare "client nou".
Cere `sudo` pentru ca nmap construieste pachetele de mana, ca `scapy` in
lectia 06, in loc sa foloseasca `connect()`.

#### 5d. Ce program ruleaza acolo (`-sV`)

```bash
nmap -sV -p 8080 127.0.0.1
```

```
PORT     STATE SERVICE VERSION
8080/tcp open  http    BaseHTTPServer 0.6 (Python 3.12.3)
```

De data asta nmap a vorbit cu serverul si a citit header-ul `Server:` din
raspuns (l-ai vazut in lectia 00). Acum un atacator stie exact ce versiune de
Python rulezi si poate cauta vulnerabilitati cunoscute pentru ea.

Opreste `app_http.py` si porneste serverul tau C++ din lectia 03
(`./bin/http_server`), apoi scaneaza iar: apare `tcpwrapped`, adica nmap nu l-a
putut identifica. Serverul tau nu trimite header `Server:`. Tot ce spui despre
tine intr-un protocol e informatie si pentru cine nu ti-e prieten.

#### 5e. Ce masini sunt in retea (`-sn`)

Porneste un al doilea container (pe gazda, alt terminal: `docker compose run
--rm shell`). In primul:

```bash
ip -br addr show eth0                    # de ex. 172.18.0.3/16
sudo nmap -sn 172.18.0.0/28              # primele 16 adrese din reteaua ta
```

```
Nmap scan report for 172.18.0.1
Host is up (0.000031s latency).
MAC Address: 7A:05:8D:F4:84:54 (Unknown)
Nmap scan report for ... (172.18.0.2)
Host is up (0.000015s latency).
Nmap done: 16 IP addresses (3 hosts up) scanned in 1.42 seconds
```

`-sn` nu scaneaza porturi, doar intreaba "cine e treaz?". In reteaua locala o
face cu ARP, intrebarea din lectia 06: verifica in alt terminal cu
`sudo tcpdump -i eth0 -n arp` si vei vedea 16 intrebari "who-has".

Foloseste primele trei numere din adresa ta si `/28`. Nu scana toata reteaua
(`/16` inseamna 65 536 de adrese si dureaza mult).

## Vezi in Wireshark

```bash
sudo tcpdump -i lo -w ~/work/07_login.pcap "port 9500 or port 9501"
```

Ruleaza ambii clienti (fara si cu `tls`). Pe gazda:

- Conexiunea pe 9500, Follow -> TCP Stream: parola, in clar.
- Conexiunea pe 9501: Wireshark scrie `TLSv1.3`, `Client Hello`, `Server Hello`,
  apoi `Application Data`. Follow -> TCP Stream arata zgomot.
- Deschide `Client Hello` si cauta `server_name: localhost`. Numele serverului
  pleaca **in clar**, inainte de encryption: cine asculta nu vede ce faci pe un
  site, dar vede pe ce site esti.

## Sarcina (fara test automat)

Fa un tabel in `notite.md` cu protocoalele din curs si raspunsul la cele trei
intrebari (poate citi altcineva? poate modifica? stiu cu cine vorbesc?):
HTTP, protocolul tau de framing din lectia 02, UDP echo, login peste TLS.
Apoi raspunde: ce ar trebui adaugat la `udp_ping` ca un atacator sa nu poata
raspunde in locul serverului?

## Intrebari de control

1. TLS a fost adaugat fara sa schimbam protocolul de login. Ce proprietate a layerelor a facut asta posibil?
2. Un site are lacat (HTTPS), dar e o pagina falsa a bancii. Ce garanteaza lacatul si ce nu?
3. De ce `LUNGIME_MAXIMA` e o decizie de protocol si nu un detaliu de implementare?
4. `nmap -sS` a aflat ca portul e deschis fara ca serverul sa observe. Ce layer a raspuns in locul programului tau?
5. Adresa sursa dintr-o datagrama UDP e un camp completat de expeditor. Ce poate face un atacator cu asta?
