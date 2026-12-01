# 08 - Hardware: UART si CRSF, protocolul din drona ta

Scop: sa cobori sub retea, pana la un fir, si sa decodezi frame-urile pe care
receptorul ELRS le trimite controlerului de zbor. Aceleasi idei ca la TCP, pe
un fir de 5 cm. 55 de minute.

```
HTTP      text cu reguli
TCP/UDP   cum ajung octetii
IP        adresare si routing
Link      Ethernet / Wi-Fi
-----------------------------------------------------------
CRSF      frame-uri: sync, length, type, payload, CRC  <-- esti aici
UART      biti pe un fir: start, 8 biti de date, stop
```

## Concept

**TLDR:** pe un fir nu exista "mesaje", exista tensiune care urca si coboara.
**UART** transforma asta in octeti. **CRSF** transforma octetii in frame-uri, cu
aceleasi piese pe care le stii: un marcaj de inceput (sync), un length, un type
si un checksum. Sunt lectiile 02 si 06, intr-un microcontroler.

**ELI10:** doi copii cu lanterne, noaptea. Intai se inteleg cat de repede
clipesc (viteza, "baud"). Apoi ca fiecare litera incepe cu o clipire lunga,
ca sa stie celalalt ca incepe (bitul de start). La sfarsitul fiecarei
propozitii spun cate litere a avut si un numar de control; daca nu iese
socoteala, propozitia se arunca si asteapta urmatoarea.

**De ce conteaza:** UART, SPI, I2C si CAN sunt in orice placa pe care o vei
atinge la ETTI: senzori, GPS, module radio, controlere de zbor. Toate
protocoalele de deasupra lor arata ca CRSF. Cand un senzor "nu raspunde", pui
un analizor logic pe fir si citesti frame-urile, exact cum ai citit pachete cu
Wireshark.

### Layer-ul de jos: UART

Un fir pentru fiecare sens (TX -> RX), plus masa. Fara semnal de ceas: cele
doua parti se inteleg **dinainte** asupra vitezei. Un octet pe fir:

```
repaus   start   b0  b1  b2  b3  b4  b5  b6  b7   stop   repaus
  1        0     x   x   x   x   x   x   x   x     1       1
```

10 biti pe fir pentru 8 biti de date. CRSF merge la 420 000 baud, deci
42 000 de octeti pe secunda. Daca cele doua capete au viteze diferite,
primesti gunoi: e primul lucru de verificat cand un UART "nu merge".

UART nu stie nimic despre mesaje. Livreaza un byte stream, exact ca TCP.
Deci ai aceeasi problema ca in lectia 02, plus una noua: firul poate strica biti.

### Layer-ul de deasupra: frame-ul CRSF

```
+--------+---------+------+--------------------+------+
| sync   | lungime | tip  | payload           | CRC8 |
| 0xC8   | 1 octet | 1 o. | length - 2 octeti  | 1 o. |
+--------+---------+------+--------------------+------+
```

| Piesa | La ce foloseste | Unde ai mai vazut-o |
|---|---|---|
| sync `0xC8` | gasesti inceputul unui frame intr-un sir de octeti | nou: TCP nu avea nevoie, nu pierdea octeti |
| length | stii unde se termina frame-ul | length prefix-ul, lectia 02 |
| type | ce fel de mesaj e (`0x16` = stick-uri, `0x14` = calitatea legaturii) | campul `protocol` din header-ul IP, lectia 06 |
| CRC8 | detectezi bitii stricati de zgomot | checksum-ul din headerele IP, TCP, UDP |

Pe unde circula, la drona ta:

```
radiocomanda  ~~~ radio ELRS ~~~>  receptor  --- fir UART, frame-uri CRSF --->  controler de zbor
```

De 50-500 de ori pe secunda (dupa cum e setat radioul), receptorul trimite un frame de tip `0x16`
cu pozitia celor 16 canale (stick-uri si comutatoare).

## Fa, nu citi

### 1. Ce iese pe fir

```bash
cd ~/protocol-lessons/08-hardware-crsf/demo
python3 crsf_gen.py | od -A d -t x1
```

`crsf_gen.py` simuleaza firul: frame-uri bune, zgomot intre ele si un frame cu un
bit stricat. Vezi doar octeti:

```
0000000 00 13 37 c8 18 16 e0 03 1f 2b c0 07 3e f0 81 0f
0000016 7c e0 03 1f f8 c0 07 3e f0 81 0f 7c db c8 0c 14
0000032 3e 46 64 08 00 04 03 3a 64 07 d5 ff c8 c8 18 16
```

Decodeaza de mana primul frame, cu creionul:

- `00 13 37`: zgomot. Nu e `c8`, il sari.
- `c8`: sync. `18`: length = 24. `16`: type = canale.
- urmatorii 22 de octeti: payload-ul. Ultimul, `db`: CRC.
- imediat dupa: `c8 0c 14` = alt frame, length 12, type `0x14` (legatura).

### 2. Lasa programul sa o faca

```bash
python3 crsf_gen.py | python3 crsf_citeste.py
```

```
octet   3: canale    roll=1500 pitch=1500 throttle=988 yaw=1500
octet  29: legatura  rssi=-62 dBm  lq=100%
octet  45: canale    roll=1800 pitch=1400 throttle=1650 yaw=1500
octet  71: CRC gresit (calculat 0x05, primit 0x4f), arunc
octet  97: canale    roll=1500 pitch=1500 throttle=988 yaw=1500
frame-uri bune: 4, octeti aruncati: 31
```

Valorile sunt in microsecunde, ca in Betaflight: 1500 = stick la centru,
988 = gaz la minim. Frame-ul de la octetul 71 avea **un singur bit** rasturnat:
CRC-ul l-a prins si frame-ul a fost aruncat. Drona nu a executat o comanda stricata.

Varianta C++, acelasi algoritm, aceeasi iesire:

```bash
make
python3 crsf_gen.py | ./bin/crsf_citeste
```

Firmware-ul controlerului de zbor e scris in C si face exact asta. Compara
`crc8` din `crsf.py` cu cea din `crsf_citeste.cpp`: 6 linii, identice ca logica.

### 3. Resincronizarea

In stream, la octetul 44, zgomotul contine chiar `c8`, octetul de sync. Citeste
in `crsf_citeste.py` cum scapa parserul: lungimea care urmeaza e imposibila
(200 > 62), deci arunca **un singur octet** si cauta mai departe. Daca ar
fi sarit peste "tot frame-ul", ar fi pierdut frame-ul bun de imediat dupa.

Strica: schimba `poz += 1` de la ramura "CRC gresit" in `poz += 2 + lungime`.
Mai gaseste toate cele 4 frame-uri bune? Dar daca muti frame-ul stricat in alt loc
in `crsf_gen.py`?

### 4. Cum incap 16 canale in 22 de octeti

Fiecare canal are 11 biti (valori 0-2047). 16 x 11 = 176 biti = 22 de octeti,
lipiti fara spatii goale: canalul 1 in bitii 0-10, canalul 2 in bitii 11-21...
Un canal incepe in mijlocul unui octet si se termina in mijlocul altuia.
Vezi `impacheteaza_canale` in `crsf.py` (5 linii) si `canal_us` in C++.

De ce atata zgarcenie? La 420 000 baud, un frame de 26 de octeti dureaza
0.6 ms. Cu 16 biti pe canal ar fi fost cu aproape 40% mai lung. Pe legatura radio,
fiecare bit in plus inseamna raza mai mica sau latenta mai mare.

### 5. Ce poate si ce nu poate CRC-ul

In `crsf_gen.py`, linia `stricat[7] ^= 0x10` rastoarna un bit. Incearca
`^= 0xFF` (8 biti). CRC-ul il prinde? Un CRC de 8 biti are 256 de valori
posibile: o stricaciune aleatoare trece neobservata cam o data la 256.
Ajunge pentru zgomot; **nu** ajunge impotriva cuiva care modifica intentionat
frame-ul si recalculeaza CRC-ul. Checksum-ul protejeaza de accidente, nu de
atacatori (lectia 07).

## Aceleasi idei, la toate nivelurile

| Problema | Pe fir (CRSF) | In retea |
|---|---|---|
| Unde incepe si unde se termina un mesaj? | sync + length | `\r\n\r\n`, `Content-Length`, length prefix |
| Ce fel de mesaj e? | octetul `type` | campul `protocol` din IP, portul din TCP/UDP |
| S-a stricat pe drum? | CRC8, arunci frame-ul | checksum-uri in IP/TCP/UDP |
| S-a pierdut. Si acum? | nimic: vine altul in cateva milisecunde | UDP: nimic. TCP: retransmite |
| Ordinea octetilor | little-endian, la bit | big-endian ("network order") |

CRSF se poarta ca UDP: nu retransmite, pentru ca pozitia stick-ului de acum
cateva milisecunde nu mai intereseaza pe nimeni. E aceeasi decizie ca la imaginea video.

## Sarcina: crsf_legatura

Scrie `crsf_legatura.py` sau `crsf_legatura.cpp`: primeste ca argument un frame
CRSF complet, in hexazecimal, de tip `0x14` (statistici de legatura) si afiseaza:

```bash
python3 crsf_legatura.py c80c143e4664080004033a6407d5
# rssi=-62 lq=100 putere=3
```

Continutul are 10 octeti. Te intereseaza: octetul 0 = RSSI (in dBm, fara
semnul minus), octetul 2 = LQ (calitatea legaturii, in procente), octetul 6 =
treapta de putere.

Frame-ul trebuie verificat, in aceasta ordine. La prima problema afisezi
mesajul si iesi cu codul 1:

| Verificare | Mesaj |
|---|---|
| primul octet e `0xC8` | `frame invalid: sync` |
| numarul de octeti = length + 2 | `frame invalid: length` |
| CRC8 peste type + payload = ultimul octet | `frame invalid: crc` |
| type e `0x14` | `frame invalid: type` |

```bash
./test.sh
```

Indiciu: functia `crc8` o poti copia din demo. In Python nu importa din
`demo/`: programul tau trebuie sa mearga singur.

Cu un adaptor USB-UART de cativa lei, legat la pinul TX al receptorului si
setat la 420 000 baud, programul asta ar citi frame-urile adevarate ale radioului tau.

## Intrebari de control

1. UART si TCP livreaza amandoua un byte stream. Ce problema are UART in plus si ce piesa din frame o rezolva?
2. De ce parserul arunca un singur octet la CRC gresit, nu tot frame-ul?
3. CRSF nu retransmite frame-urile pierdute. De ce e asta decizia corecta aici?
4. Ia orice protocol nou (I2C, CAN, MAVLink, Bluetooth). Ce 4 intrebari ii pui ca sa il intelegi repede?
