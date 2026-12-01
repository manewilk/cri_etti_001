// Citeste un byte stream de la intrarea standard si scoate frame-urile CRSF valide.
//   python3 crsf_gen.py | ./bin/crsf_citeste
// Acelasi algoritm ca in crsf_citeste.py. Asa arata, in mare, si codul din
// firmware-ul controlerului de zbor (Betaflight), care e scris in C.
#include <cstdint>
#include <cstdio>
#include <vector>

const uint8_t SYNC = 0xC8;
const uint8_t TIP_LEGATURA = 0x14;
const uint8_t TIP_CANALE = 0x16;

// CRC-8 cu polinomul 0xD5 peste n octeti
static uint8_t crc8(const uint8_t* date, size_t n) {
    uint8_t crc = 0;
    for (size_t i = 0; i < n; i++) {
        crc ^= date[i];
        for (int bit = 0; bit < 8; bit++) {
            crc = (crc & 0x80) ? (uint8_t)((crc << 1) ^ 0xD5) : (uint8_t)(crc << 1);
        }
    }
    return crc;
}

// Canalul "care" (0..15): 11 biti incepand de la bitul 11*care din payload
static int canal_us(const uint8_t* payload, int care) {
    int valoare = 0;
    for (int b = 0; b < 11; b++) {
        int bit = 11 * care + b;
        if (payload[bit / 8] & (1 << (bit % 8))) valoare |= 1 << b;
    }
    return (valoare * 5 + 4) / 8 + 880;         // 172..1811 -> 988..2012 microsecunde
}

int main() {
    std::vector<uint8_t> stream;
    int c;
    while ((c = getchar()) != EOF) stream.push_back((uint8_t)c);

    size_t poz = 0;
    int bune = 0, aruncati = 0;
    while (poz < stream.size()) {
        if (stream[poz] != SYNC) { poz++; aruncati++; continue; }       // nu e inceput de frame
        if (poz + 2 > stream.size()) break;
        size_t lungime = stream[poz + 1];
        if (lungime < 2 || lungime > 62) { poz++; aruncati++; continue; }   // sync fals
        if (poz + 2 + lungime > stream.size()) break;                   // frame incomplet

        const uint8_t* corp = &stream[poz + 2];                         // type + payload
        uint8_t crc_primit = stream[poz + 1 + lungime];
        uint8_t crc_calculat = crc8(corp, lungime - 1);
        if (crc_calculat != crc_primit) {
            printf("octet %3zu: CRC gresit (calculat 0x%02x, primit 0x%02x), arunc\n",
                   poz, crc_calculat, crc_primit);
            poz++; aruncati++;
            continue;
        }

        uint8_t tip = corp[0];
        const uint8_t* payload = corp + 1;
        if (tip == TIP_CANALE) {
            printf("octet %3zu: canale    roll=%d pitch=%d throttle=%d yaw=%d\n", poz,
                   canal_us(payload, 0), canal_us(payload, 1),
                   canal_us(payload, 2), canal_us(payload, 3));
        } else if (tip == TIP_LEGATURA) {
            printf("octet %3zu: legatura  rssi=-%d dBm  lq=%d%%\n", poz, payload[0], payload[2]);
        } else {
            printf("octet %3zu: tip necunoscut 0x%02x\n", poz, tip);
        }
        bune++;
        poz += 2 + lungime;                                           // sari peste tot frame-ul
    }
    printf("frame-uri bune: %d, octeti aruncati: %d\n", bune, aruncati);
}
