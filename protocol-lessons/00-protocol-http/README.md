# 00 - Ce e un protocol + HTTP dezbracat

Scop: sa poti spune in 3 propozitii ce e un protocol si sa trimiti un request
HTTP fara browser, fara `curl`, fara Python: doar text tastat de mana. 25 de minute.

```
HTTP      text cu reguli            <-- esti aici
TCP/UDP   cum ajung octetii
IP        adresare si routing
Link      Ethernet / Wi-Fi
```

## Concept

**TLDR:** protocol = **format** + **ordine** + **ce faci la eroare**. HTTP e un
protocol in care toate trei sunt text simplu, de aceea il poti vorbi tastand.

**ELI10:** la un restaurant spui "o pizza, va rog" (format), intai comanzi si
abia apoi primesti mancarea (ordine), iar daca nu au pizza chelnerul zice "nu
avem" in loc sa taca (eroare). Browserul si serverul fac exact asta, doar ca
in scris.

**De ce conteaza:** cand ceva "nu merge" intre doua programe, primul lucru pe
care il face un inginer e sa se uite la ce se trimite de fapt pe fir. Dupa
lectia asta stii ca se poate si stii cum.

### Morse-ul vostru era deja un protocol

In `hopa_morse.py` ati codat text in sunete. Aveati toate cele trei piese:

| Piesa | In Morse | In HTTP |
|---|---|---|
| Format | punct = scurt, linie = lung, pauza intre litere | `GET /path HTTP/1.1`, apoi headere `Nume: valoare` |
| Ordine | intai chemi statia, apoi transmiti, la final "terminat" | intai request-ul, apoi response-ul |
| Erori | 8 puncte la rand = "am gresit, anulez" | status codes: 404, 500... |

### Layerele

Niciun protocol nu face totul. HTTP stie ce inseamna `GET`, dar habar nu are
cum ajung octetii la server: asta e treaba lui TCP. TCP nu stie pe unde trece
drumul: asta e treaba lui IP. Fiecare layer pune mesajul celui de deasupra
intr-un "plic" al lui (un header) si il da mai jos. Se numeste **encapsulation**.

## Fa, nu citi

### 1. Porneste o aplicatie HTTP

T1:

```bash
cd ~/protocol-lessons/00-protocol-http/demo
python3 app_http.py
```

E un inlocuitor pentru aplicatia voastra CherryPy: un framework care vorbeste
HTTP in locul tau. (Daca aveti aplicatia CherryPy la indemana, folositi-o pe ea.)

T2, intai cum stii deja:

```bash
curl -v http://localhost:8080/salut
```

Liniile cu `>` sunt ce a trimis `curl`. Liniile cu `<` sunt ce a raspuns serverul.

### 2. Acum fara curl: tasteaza request-ul de mana

T2:

```bash
nc -C localhost 8080
```

`nc` deschide o conexiune si trimite ce tastezi (`-C` = termina liniile cu
`\r\n`, cum cere HTTP). Tasteaza exact, cu Enter dupa fiecare linie si **inca
un Enter la final** (linia goala inseamna "am terminat headerele"):

```
GET /salut HTTP/1.1
Host: localhost

```

Primesti:

```
HTTP/1.0 200 OK
Server: BaseHTTP/0.6 Python/3.12.3
Content-Type: text/plain; charset=utf-8
Content-Length: 31

Salut! Ai cerut path-ul /salut
```

Tocmai ai fost tu browserul. HTTP e doar text trimis printr-o conexiune.

### 3. Incalca protocolul

Ce raspunde serverul la fiecare? (Porneste `nc -C localhost 8080` de fiecare data.)

| Tastezi | Ce regula ai incalcat | Ce primesti |
|---|---|---|
| `SALUT / HTTP/1.1` + linie goala | method necunoscut | `501 Unsupported method` |
| `bla` + linie goala | formatul primei linii | `400 Bad request syntax` |
| `GET /salut HTTP/1.1` si atat, fara linia goala | n-ai terminat request-ul | nimic: serverul asteapta |

Ultimul caz e cel mai important: serverul **nu are de unde sti** ca ai terminat
pana nu vede linia goala. Tine minte asta pentru lectia 02.

### 4. Vezi layerele

T3:

```bash
sudo tshark -i lo -f "tcp port 8080" -Y http.request -V | grep -E "^[A-Z]"
```

T2: `curl -s localhost:8080/ > /dev/null`. In T3 apare:

```
Frame 6: 143 bytes on wire ...
Ethernet II, Src: 00:00:00_00:00:00 ...
Internet Protocol Version 4, Src: 127.0.0.1, Dst: 127.0.0.1
Transmission Control Protocol, Src Port: 45438, Dst Port: 8080, Seq: 1, Ack: 1, Len: 77
Hypertext Transfer Protocol
```

Patru plicuri unul in altul, pentru un request de 77 de octeti. (Adresele
Ethernet sunt zero pentru ca pe `lo`, interfata "catre mine insumi", nu
exista un fir adevarat.) Fara `| grep ...` vezi fiecare camp din fiecare header.

### 5. Uneltele pe care le folosesti in toate lectiile

```bash
ip -br addr              # ce adrese IP ai
ss -tulpn                # ce porturi TCP/UDP asculta si ce proces le tine
nc localhost 8080        # client improvizat pentru orice protocol text
sudo tcpdump -i lo -n port 8080      # pachetele, cate o linie fiecare
sudo tcpdump -i lo -A port 8080      # la fel, plus continutul ca text
```

Ruleaza `ss -tulpn` cat timp merge `app_http.py` si gaseste linia cu `:8080`.

## Vezi in Wireshark

```bash
sudo tcpdump -i lo -w ~/work/00_http.pcap port 8080
# in alt terminal: curl localhost:8080/salut   apoi Ctrl+C la tcpdump
```

Deschide `etti-an1/work/00_http.pcap` pe gazda. Clic dreapta pe orice pachet ->
Follow -> TCP Stream: vezi request-ul (rosu) si response-ul (albastru) ca text,
exact ce ai tastat la pasul 2.

## Intrebari de control

1. Care sunt cele trei lucruri pe care le stabileste orice protocol?
2. De unde stie un server HTTP ca s-au terminat headerele request-ului?
3. `curl` a trimis un header `User-Agent`. Tu nu l-ai tastat si a mers. Ce spune asta despre headere?
4. Numara pachetele din captura. De ce sunt circa 10 pentru un singur request? (Raspunsul vine in lectia 01.)
