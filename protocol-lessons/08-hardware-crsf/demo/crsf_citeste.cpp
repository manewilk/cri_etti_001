// Citeste un flux de octeti de la intrarea standard si scoate cadrele CRSF valide.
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

// Canalul "care" (0..15): 11 biti incepand de la bitul 11*care din continut
static int canal_us(const uint8_t* continut, int care) {
    int valoare = 0;
    for (int b = 0; b < 11; b++) {
        int bit = 11 * care + b;
        if (continut[bit / 8] & (1 << (bit % 8))) valoare |= 1 << b;
    }
    return (valoare * 5 + 4) / 8 + 880;         // 172..1811 -> 988..2012 microsecunde
}

int main() {
    std::vector<uint8_t> flux;
    int c;
    while ((c = getchar()) != EOF) flux.push_back((uint8_t)c);

    size_t poz = 0;
    int bune = 0, aruncati = 0;
    while (poz < flux.size()) {
        if (flux[poz] != SYNC) { poz++; aruncati++; continue; }       // nu e inceput de cadru
        if (poz + 2 > flux.size()) break;
        size_t lungime = flux[poz + 1];
        if (lungime < 2 || lungime > 62) { poz++; aruncati++; continue; }   // sync fals
        if (poz + 2 + lungime > flux.size()) break;                   // cadru incomplet

        const uint8_t* corp = &flux[poz + 2];                         // tip + continut
        uint8_t crc_primit = flux[poz + 1 + lungime];
        uint8_t crc_calculat = crc8(corp, lungime - 1);
        if (crc_calculat != crc_primit) {
            printf("octet %3zu: CRC gresit (calculat 0x%02x, primit 0x%02x), arunc\n",
                   poz, crc_calculat, crc_primit);
            poz++; aruncati++;
            continue;
        }

        uint8_t tip = corp[0];
        const uint8_t* continut = corp + 1;
        if (tip == TIP_CANALE) {
            printf("octet %3zu: canale    roll=%d pitch=%d throttle=%d yaw=%d\n", poz,
                   canal_us(continut, 0), canal_us(continut, 1),
                   canal_us(continut, 2), canal_us(continut, 3));
        } else if (tip == TIP_LEGATURA) {
            printf("octet %3zu: legatura  rssi=-%d dBm  lq=%d%%\n", poz, continut[0], continut[2]);
        } else {
            printf("octet %3zu: tip necunoscut 0x%02x\n", poz, tip);
        }
        bune++;
        poz += 2 + lungime;                                           // sari peste tot cadrul
    }
    printf("cadre bune: %d, octeti aruncati: %d\n", bune, aruncati);
}
