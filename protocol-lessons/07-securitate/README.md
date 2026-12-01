# 07 - Securitate: cine mai asculta si cine minte

Scop: sa prinzi o parola din retea cu `tcpdump`, sa repari cu TLS si sa vezi
de ce un protocol nu are voie sa creada ce i se trimite. 45 de minute.

```
HTTP      text cu reguli
  TLS     tunel criptat             <-- esti aici: un strat nou, intre HTTP si TCP
TCP/UDP   cum ajung octetii
IP        adresare si rutare
Link      Ethernet / Wi-Fi
```

## Concept

**TLDR:** TCP, UDP, IP si HTTP nu ascund nimic si nu verifica pe nimeni: oricine
de pe drum poate **citi**, **modifica** sau **se poate da drept** celalalt.
Securitatea se adauga ca strat separat (TLS), iar protocolul tau trebuie sa
trateze orice primeste ca posibil ostil.

**ELI10:** tot ce am trimis pana acum erau carti postale: postasul, vecinul,
oricine le poate citi. TLS e un plic sigilat, plus un buletin aratat la
inceput ca sa stii ca vorbesti cu cine crezi. Iar "nu crede ce primesti"
inseamna: daca pe colet scrie "contine 1 kg" si tu ai adus un camion ca asa
scria, ai fost pacalit.

**De ce conteaza:** protocoalele de pana acum au fost gandite cand reteaua
insemna cateva universitati care se cunosteau intre ele. Azi, orice port
deschis pe internet e scanat in cateva minute. Aproape toate vulnerabilitatile
celebre sunt un protocol care a crezut un camp din antet (Heartbleed: o
lungime mincinoasa, exact ca la pasul 4 de mai jos).

### Cele trei intrebari de securitate

| Intrebare | Numele | Ce o rezolva in TLS |
|---|---|---|
| Poate citi altcineva? | confidentialitate | criptare |
| Poate modifica cineva pe drum? | integritate | cod de autentificare pe fiecare bucata |
| Vorbesc cu cine cred? | autenticitate | certificat |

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
S-a adaugat doar un strat sub el. Deschide `login_server.py`: diferenta e o
singura linie, `context.wrap_socket(conn)`. Asta e puterea straturilor, si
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

### 4. Nu crede ce scrie in antet

In lectia 02, protocolul nostru incepea cu 4 octeti de lungime. Ce se
intampla daca un client minte?

T1:

```bash
cd ~/protocol-lessons/02-framing/demo
python3 cadru_server.py          # sau ./bin/cadru_server
```

T2:

```bash
python3 ~/protocol-lessons/07-securitate/demo/lungime_rea.py
```

```
am anuntat un mesaj de 4 GB si nu trimit nimic
serverul a inchis conexiunea: a verificat lungimea. Corect.
```

Serverul a rezistat datorita unei singure verificari. In `cadru.py`, schimba
`LUNGIME_MAXIMA` in `10**12` si ruleaza iar: acum serverul asteapta la
nesfarsit 4 GB care nu vin, si pentru ca serveste un singur client o data,
nimeni altcineva nu mai poate intra. Un singur pachet de 4 octeti l-a scos din
functiune. (Pune valoarea la loc.)

Regula: **orice camp venit din retea e o afirmatie, nu un fapt.** Lungimi,
indecsi, nume de fisiere: toate se verifica inainte de folosire. In C++
miza e mai mare decat in Python: o lungime crezuta orbeste inseamna scris in
afara bufferului.

### 5. Ce vede un atacator din afara: scanarea de porturi

Porneste doua-trei servere din lectiile anterioare, apoi:

```bash
ss -tulpn                                # ce stii tu ca ai deschis
nmap -sT -p 8000-9600 127.0.0.1          # ce vede oricine din retea
```

`nmap -sT` incearca un `connect()` pe fiecare port: handshake-ul din lectia 01
reuseste = port deschis; RST = inchis. Fiecare port deschis e o usa. Regula:
deschide doar ce trebuie, asculta pe `127.0.0.1` in loc de `0.0.0.0` cand
serviciul e doar pentru masina ta.

Scaneaza doar masini care sunt ale tale. Scanarea retelelor altora e, in
multe locuri, ilegala.

## Vezi in Wireshark

```bash
sudo tcpdump -i lo -w ~/work/07_login.pcap "port 9500 or port 9501"
```

Ruleaza ambii clienti (fara si cu `tls`). Pe gazda:

- Conexiunea pe 9500, Follow -> TCP Stream: parola, in clar.
- Conexiunea pe 9501: Wireshark scrie `TLSv1.3`, `Client Hello`, `Server Hello`,
  apoi `Application Data`. Follow -> TCP Stream arata zgomot.
- Deschide `Client Hello` si cauta `server_name: localhost`. Numele serverului
  pleaca **in clar**, inainte de criptare: cine asculta nu vede ce faci pe un
  site, dar vede pe ce site esti.

## Sarcina (fara test automat)

Fa un tabel in `notite.md` cu protocoalele din curs si raspunsul la cele trei
intrebari (poate citi altcineva? poate modifica? stiu cu cine vorbesc?):
HTTP, protocolul tau de framing din lectia 02, UDP echo, login peste TLS.
Apoi raspunde: ce ar trebui adaugat la `udp_ping` ca un atacator sa nu poata
raspunde in locul serverului?

## Intrebari de control

1. TLS a fost adaugat fara sa schimbam protocolul de login. Ce proprietate a straturilor a facut asta posibil?
2. Un site are lacat (HTTPS), dar e o pagina falsa a bancii. Ce garanteaza lacatul si ce nu?
3. De ce `LUNGIME_MAXIMA` e o decizie de protocol si nu un detaliu de implementare?
4. Adresa sursa dintr-o datagrama UDP e un camp completat de expeditor. Ce poate face un atacator cu asta?
