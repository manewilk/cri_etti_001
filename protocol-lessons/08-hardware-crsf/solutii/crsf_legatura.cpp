// Decodeaza UN cadru CRSF de statistici de legatura (tip 0x14), primit ca hex.
//   ./crsf_legatura c80c143e4664080004033a6407<crc>
//   -> rssi=-62 lq=100 putere=3
// Cod de iesire 1 si mesajul "cadru invalid: <motiv>" daca ceva nu se potriveste.
#include <cstdint>
#include <cstdio>
#include <string>
#include <vector>

const uint8_t SYNC = 0xC8;
const uint8_t TIP_LEGATURA = 0x14;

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

static int invalid(const char* motiv) {
    printf("cadru invalid: %s\n", motiv);
    return 1;
}

int main(int argc, char** argv) {
    std::string hex;
    for (int i = 1; i < argc; i++) hex += argv[i];

    std::vector<uint8_t> cadru;
    for (size_t i = 0; i + 1 < hex.size(); i += 2) {
        cadru.push_back((uint8_t)std::stoi(hex.substr(i, 2), nullptr, 16));
    }

    if (cadru.size() < 4 || cadru[0] != SYNC) return invalid("sync");
    size_t lungime = cadru[1];
    if (cadru.size() != lungime + 2) return invalid("lungime");
    const uint8_t* corp = &cadru[2];                            // tip + continut
    if (crc8(corp, lungime - 1) != cadru.back()) return invalid("crc");
    if (corp[0] != TIP_LEGATURA) return invalid("tip");

    const uint8_t* continut = corp + 1;
    printf("rssi=-%d lq=%d putere=%d\n", continut[0], continut[2], continut[6]);
}
