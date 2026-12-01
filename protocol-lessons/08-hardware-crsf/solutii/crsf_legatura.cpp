// Decodeaza UN frame CRSF de statistici de legatura (tip 0x14), primit ca hex.
//   ./crsf_legatura c80c143e4664080004033a6407<crc>
//   -> rssi=-62 lq=100 putere=3
// Cod de iesire 1 si mesajul "frame invalid: <motiv>" daca ceva nu se potriveste.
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
    printf("frame invalid: %s\n", motiv);
    return 1;
}

int main(int argc, char** argv) {
    std::string hex;
    for (int i = 1; i < argc; i++) hex += argv[i];

    std::vector<uint8_t> frame;
    for (size_t i = 0; i + 1 < hex.size(); i += 2) {
        frame.push_back((uint8_t)std::stoi(hex.substr(i, 2), nullptr, 16));
    }

    if (frame.size() < 4 || frame[0] != SYNC) return invalid("sync");
    size_t lungime = frame[1];
    if (frame.size() != lungime + 2) return invalid("length");
    const uint8_t* corp = &frame[2];                            // type + payload
    if (crc8(corp, lungime - 1) != frame.back()) return invalid("crc");
    if (corp[0] != TIP_LEGATURA) return invalid("type");

    const uint8_t* payload = corp + 1;
    printf("rssi=-%d lq=%d putere=%d\n", payload[0], payload[2], payload[6]);
}
