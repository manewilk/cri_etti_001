# 02 - Stream, nu mesaje: de ce iti trebuie un protocol peste TCP

Scop: sa vezi cu ochii tai ca TCP nu pastreaza granitele dintre mesaje si sa
scrii un protocol care rezolva asta. E cea mai importanta lectie din curs. 30 de minute.

```
HTTP      text cu reguli            <-- protocolul TAU sta aici, langa HTTP
TCP/UDP   cum ajung octetii         <-- esti aici (TCP)
IP        adresare si routing
Link      Ethernet / Wi-Fi
```

## Concept

**TLDR:** TCP transporta un **byte stream** (un sir de octeti), nu mesaje. Doua `send` pot ajunge
intr-un singur `recv`, iar un `send` poate ajunge in cinci `recv`. Unde se
termina un mesaj trebuie sa spuna protocolul tau. Asta se numeste **framing**.

**ELI10:** TCP e un furtun cu apa. Torni doua pahare la un capat; la celalalt
capat curge apa, nu "doua pahare". Daca vrei sa stii cat era un pahar, trebuie
sa va intelegeti dinainte: ori pui un semn intre ele, ori anunti inainte cata
apa urmeaza.

**De ce conteaza:** e bug-ul numarul 1 in programele de retea scrise de
incepatori. Merge perfect pe calculatorul tau, cu mesaje mici, si se strica in
productie, sub incarcare. Cine a inteles lectia asta nu il mai face.

### Cele doua solutii

| Solutia | Cum arata | Cine o foloseste |
|---|---|---|
| **Delimiter**: un semn care nu apare in mesaj | `mesaj\n` | headerele HTTP (`\r\n\r\n`), SMTP, Redis |
| **Length prefix**: spui dinainte cati octeti urmeaza | `[4 octeti: N][N octeti]` | body-ul HTTP (`Content-Length`), TLS, Kafka, aproape orice protocol binar |

HTTP le foloseste pe amandoua: delimiter pentru headere, length pentru body.
De aceea, in lectia 00, serverul astepta linia goala.

## Fa, nu citi

### 1. Lipit: doua mesaje ajung ca unul

T1:

```bash
cd ~/protocol-lessons/02-framing/demo
python3 stream_server.py
```

T2:

```bash
cd ~/protocol-lessons/02-framing/demo
python3 lipit_client.py
```

Clientul a facut doua `send`: `b"unu"` si `b"doi"`. Serverul afiseaza:

```
  recv #1:      6 octeti  b'unudoi'
```

Un singur `recv`, cu ambele mesaje lipite. Nu mai ai de unde sti ca au fost doua.

### 2. Taiat: un mesaj ajunge in bucati

```bash
python3 taiat_client.py
```

Clientul a facut un singur `send` de 300 000 de octeti. Serverul:

```
  recv #1:  65536 octeti
  recv #2:  65536 octeti
  recv #3:  63589 octeti
  ...
client plecat dupa 5 apeluri recv
```

Numarul si marimea bucatilor difera de la o rulare la alta. Nu te poti baza pe ele.

Opreste `stream_server.py`.

### 3. Repara: protocol cu length prefix

Citeste `framing.py` (40 de linii). Protocolul:

```
+-----------------------+--------------------+
| length: 4 octeti      | payload: N octeti  |
| big-endian            |                    |
+-----------------------+--------------------+
```

Piesa cheie e `primeste_exact(sock, n)`: apeleaza `recv` in bucla pana are
exact `n` octeti. Cu ea citesti intai 4 octeti (lungimea), apoi exact atatia
cat spune lungimea.

T1: `python3 framing_server.py`   T2: `python3 framing_client.py`

```
raspuns de 3 octeti: b'UNU'
raspuns de 3 octeti: b'DOI'
raspuns de 300000 octeti: b'XXXXXXXXXXXXXXXXXXXX'
```

Trei mesaje trimise, trei mesaje primite, indiferent cum le-a taiat TCP.

### 4. Acelasi protocol, alt limbaj

T1: opreste serverul Python, apoi:

```bash
make
./bin/framing_server
```

T2: `python3 framing_client.py` merge la fel. Compara `primeste_exact` din
`framing.py` cu cea din `framing_server.cpp`. In C++ apare `ntohl` ("network to
host long"): lungimea vine pe fir cu octetul mare primul, ca portul din lectia 01.

### 5. Strica ceva

- In `framing.py`, schimba `"!I"` in `"<I"` (little-endian) doar in
  `trimite_mesaj` si ruleaza clientul cu serverul C++. Serverul refuza: a citit
  lungimea 3 ca fiind 50 331 648. **Ambele parti trebuie sa respecte acelasi format, la octet.**
- Ce se intampla daca un client anunta 4 GB si nu trimite nimic? Vezi
  `LUNGIME_MAXIMA` in cod; revenim in lectia 07.

## Vezi in Wireshark

```bash
sudo tcpdump -i lo -w ~/work/02_stream.pcap port 9000
```

Ruleaza `stream_server.py` + `lipit_client.py`, apoi deschide captura:

- Sunt **doua** pachete cu date (`Len=3` fiecare), desi serverul a facut un
  singur `recv`. Pachetele de pe fir si apelurile `recv` nu au legatura unele cu altele.
- Urmareste `Seq`: primul pachet are `Seq=1`, al doilea `Seq=4`. Numarul de
  secventa creste cu exact cati octeti s-au trimis. Asa numara TCP octetii,
  nu mesajele.

## Sarcina: linii_server

Scrie `linii_server.py` sau `linii_server.cpp`: un server TCP pe portul **9200**
care foloseste cealalta solutie, **delimiter-ul**. Un mesaj = o linie terminata
cu `\n`. Pentru fiecare linie primita raspunde `OK <n>\n`, unde `n` e numarul de
octeti din linie (fara `\n`).

```
client trimite:  "ab\ncde\n"      (intr-un singur send)
server raspunde: "OK 2\nOK 3\n"

client trimite:  "ef"  ... pauza ...  "gh\n"
server raspunde: "OK 4\n"
```

```bash
./test.sh
```

Indiciu: tine un buffer cu ce ai primit si inca nu ai procesat. Dupa fiecare
`recv` adauga la buffer, apoi scoate din el toate liniile complete. Ce ramane
e o linie neterminata: asteapta urmatorul `recv`.

## Intrebari de control

1. De ce "merge pe calculatorul meu" nu dovedeste ca un program de retea e corect?
2. Cand alegi delimiter si cand length prefix? (Gandeste-te: ce faci daca mesajul contine `\n`?)
3. De ce `primeste_exact` are o bucla? Ce garanteaza `recv(n)` despre cati octeti intoarce?
4. Un mesaj `b"unu"` pleaca pe fir drept `00 00 00 03 75 6e 75`. Cum ar arata `b"salut"`?
