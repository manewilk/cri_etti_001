# 03 - Server HTTP in C++: ce facea framework-ul pentru tine

Scop: sa scrii un server HTTP adevarat, fara nicio biblioteca, si sa il
deschizi in browser. Inchide cercul cu sedinta despre CherryPy. 25 de minute.

```
HTTP      text cu reguli            <-- esti aici, de data asta ca autor
TCP/UDP   cum ajung octetii
IP        adresare si routing
Link      Ethernet / Wi-Fi
```

## Concept

**TLDR:** un server HTTP = serverul TCP din lectia 01 + framing-ul din lectia
02 (citeste pana la `\r\n\r\n`) + trei cuvinte de despartit din prima linie +
un response text cu `Content-Length` corect.

**ELI10:** CherryPy era un chelner angajat: tu doar gateai (`return "salut"`),
el lua comanda si ducea farfuria. Azi esti tu chelnerul: asculti comanda cuvant
cu cuvant si duci farfuria cu mana ta. Dupa asta stii exact ce face un chelner.

**De ce conteaza:** orice framework web (CherryPy, Flask, FastAPI, nginx) face
asta in spate. Cand un framework se poarta ciudat, cine stie ce e dedesubt
gaseste problema in minute. Iar pe un microcontroler (ESP32) nu ai framework:
serverul web al unui senzor IoT arata exact ca programul de aici.

### Anatomia unui schimb HTTP

```
request:   GET /path HTTP/1.1\r\n          <- method, path, versiune
           Host: localhost\r\n             <- headere: Nume: valoare
           \r\n                            <- linie goala: gata headerele

response:  HTTP/1.1 200 OK\r\n             <- versiune, status code, explicatie
           Content-Type: text/plain\r\n
           Content-Length: 14\r\n          <- cati octeti are body-ul
           \r\n
           salut din C++\n                 <- body: exact 14 octeti
```

## Fa, nu citi

### 1. Clientul, de mana (Python)

T1: porneste aplicatia din lectia 00 (`python3 ../../00-protocol-http/demo/app_http.py`).

T2:

```bash
cd ~/protocol-lessons/03-http-server/demo
python3 http_client.py /salut
```

`http_client.py` face in cod ce ai tastat tu in `nc`: deschide un socket,
trimite textul request-ului, citeste pana inchide serverul. Fara `requests`, fara `urllib`.

Cu internet merge si catre un site real: `python3 http_client.py / example.com 80`.

Opreste `app_http.py`.

### 2. Serverul, de mana (C++)

T1:

```bash
make
./bin/http_server
```

T2:

```bash
curl -v localhost:8080/
curl -v localhost:8080/altceva
python3 http_client.py /
```

In T1 serverul afiseaza request-ul exact cum l-a primit. Citeste `http_server.cpp`
(60 de linii) si gaseste:

- `citeste_headere`: framing-ul din lectia 02, cu delimiter-ul `\r\n\r\n`;
- `istringstream >> method >> path >> versiune`: tot parsing-ul de care ai nevoie;
- `raspunde`: `Content-Length` calculat din marimea body-ului, nu scris de mana.

### 3. In browser

Ca sa ajungi din browserul de pe gazda la serverul din container, portul
trebuie publicat. Opreste containerul si porneste-l asa:

```bash
docker compose run --rm --name lab -p 8080:8080 shell
```

Porneste `./bin/http_server` si deschide `http://localhost:8080/` in browser.
In T1 vezi ce headere trimite un browser adevarat: mult mai multe decat `curl`.
Vezi si al doilea request, pe care nu l-ai facut tu: `GET /favicon.ico`.

### 4. Strica ceva

| Ce schimbi in `raspunde` | Ce face `curl -v` | De ce |
|---|---|---|
| `Content-Length` cu 5 mai mare decat body-ul | afiseaza body-ul, apoi eroarea "transfer closed with 5 bytes remaining to read" | clientul crede header-ul si asteapta octeti care nu mai vin |
| `Content-Length` cu 5 mai mic | afiseaza body-ul taiat | clientul citeste exact cat i s-a promis |
| stergi `"\r\n"` de dinaintea body-ului | eroare sau body gol | fara linia goala, body-ul arata ca un header stricat |

Un octet gresit in header si protocolul nu mai merge. De aceea lungimea se
calculeaza, nu se scrie de mana.

## Vezi in Wireshark

```bash
sudo tcpdump -i lo -w ~/work/03_http.pcap port 8080
```

Fa un `curl localhost:8080/`, deschide captura pe gazda:

- Follow -> TCP Stream: request-ul lui `curl` si response-ul **tau**, scris in C++.
- In lista de pachete, Wireshark scrie `HTTP` la coloana Protocol si
  `GET / HTTP/1.1`, `HTTP/1.1 200 OK` la Info. A recunoscut protocolul doar
  din text: serverul tau e, pentru restul lumii, un server HTTP ca oricare altul.

## Sarcina: http_mini

Scrie `http_mini.cpp` sau `http_mini.py` (direct peste socket, fara
`http.server`): un server HTTP pe portul **8081** cu regulile:

| Request | Status code | Body |
|---|---|---|
| `GET /` | 200 | `salut\n` |
| `GET /eco/<text>` | 200 | `<text>\n` (de ex. `/eco/drona` -> `drona\n`) |
| `GET` orice altceva | 404 | `nu exista\n` |
| alt method (`POST`...) | 405 | `doar GET\n` |

`Content-Length` trebuie sa fie corect, iar serverul trebuie sa mearga si cand
request-ul soseste in doua bucati.

```bash
curl -i localhost:8081/eco/drona
./test.sh
```

Indiciu: copiaza `demo/http_server.cpp` si adauga ramuri la `if`.

## Intrebari de control

1. Care doua lectii anterioare sunt "ascunse" in acest server?
2. De ce trimitem `Connection: close`? Ce ar trebui sa faca serverul ca sa primeasca mai multe request-uri pe aceeasi conexiune?
3. Serverul nostru serveste un client o data. Ce se intampla cu al doilea browser cat timp primul tine conexiunea deschisa?
4. HTTPS e acelasi text, intr-un tunel criptat. In ce layer ar sta encryption-ul? (Lectia 07.)
