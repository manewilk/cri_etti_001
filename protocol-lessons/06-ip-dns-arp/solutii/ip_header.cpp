// Decodeaza un header IPv4 (20 de octeti) primit ca text hexazecimal.
//   ./ip_header 450000281c46400040063c9bac1200025db8d822
//   -> versiune=4 ttl=64 protocol=TCP sursa=172.18.0.2 destinatie=93.184.216.34
#include <cstdint>
#include <cstdio>
#include <string>
#include <vector>

int main(int argc, char** argv) {
    if (argc < 2) { fprintf(stderr, "folosire: %s ANTET_HEX\n", argv[0]); return 1; }
    std::string hex = argv[1];

    // Doua cifre hex = un octet
    std::vector<uint8_t> o;
    for (size_t i = 0; i + 1 < hex.size(); i += 2) {
        o.push_back((uint8_t)std::stoi(hex.substr(i, 2), nullptr, 16));
    }
    if (o.size() < 20) { fprintf(stderr, "un header IPv4 are minim 20 de octeti\n"); return 1; }

    // Un header e doar o intelegere despre ce inseamna octetul de la fiecare pozitie.
    int versiune = o[0] >> 4;           // primii 4 biti din octetul 0
    int ttl      = o[8];                // octetul 8
    int protocol = o[9];                // octetul 9
    // sursa: octetii 12-15, destinatia: octetii 16-19

    std::string nume = protocol == 1  ? "ICMP"
                     : protocol == 6  ? "TCP"
                     : protocol == 17 ? "UDP"
                     : std::to_string(protocol);

    printf("versiune=%d ttl=%d protocol=%s sursa=%d.%d.%d.%d destinatie=%d.%d.%d.%d\n",
           versiune, ttl, nume.c_str(),
           o[12], o[13], o[14], o[15],
           o[16], o[17], o[18], o[19]);
}
