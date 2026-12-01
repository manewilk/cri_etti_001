// Server echo cu incadrare: 4 octeti de lungime (big-endian) + continut. Port 9000.
// Vorbeste ACELASI protocol ca cadru_server.py, deci merge cu cadru_client.py.
#include <arpa/inet.h>
#include <sys/socket.h>
#include <unistd.h>
#include <cctype>
#include <cstdint>
#include <cstdio>
#include <cstdlib>
#include <string>

const uint32_t LUNGIME_MAXIMA = 1'000'000;   // vezi lectia 07

static void verifica(long rezultat, const char* ce) {
    if (rezultat < 0) { perror(ce); exit(1); }
}

// Citeste exact n octeti, oricate recv ar fi nevoie. false = conexiune inchisa.
static bool primeste_exact(int sock, char* unde, size_t n) {
    size_t avem = 0;
    while (avem < n) {
        ssize_t k = recv(sock, unde + avem, n - avem, 0);
        if (k <= 0) return false;
        avem += (size_t)k;
    }
    return true;
}

// send poate trimite mai putin decat i-ai cerut; repetam pana pleaca tot.
static bool trimite_tot(int sock, const char* date, size_t n) {
    size_t trimis = 0;
    while (trimis < n) {
        ssize_t k = send(sock, date + trimis, n - trimis, 0);
        if (k <= 0) return false;
        trimis += (size_t)k;
    }
    return true;
}

static bool primeste_mesaj(int sock, std::string& mesaj) {
    uint32_t lungime_retea;
    if (!primeste_exact(sock, (char*)&lungime_retea, 4)) return false;
    uint32_t lungime = ntohl(lungime_retea);          // network -> host byte order
    if (lungime > LUNGIME_MAXIMA) {
        printf("  refuzat: mesaj prea mare (%u octeti)\n", lungime);
        return false;
    }
    mesaj.resize(lungime);
    return lungime == 0 || primeste_exact(sock, mesaj.data(), lungime);
}

static bool trimite_mesaj(int sock, const std::string& mesaj) {
    uint32_t lungime_retea = htonl((uint32_t)mesaj.size());
    return trimite_tot(sock, (const char*)&lungime_retea, 4) &&
           trimite_tot(sock, mesaj.data(), mesaj.size());
}

int main() {
    int srv = socket(AF_INET, SOCK_STREAM, 0);
    verifica(srv, "socket");
    int da = 1;
    setsockopt(srv, SOL_SOCKET, SO_REUSEADDR, &da, sizeof da);

    sockaddr_in adresa{};
    adresa.sin_family = AF_INET;
    adresa.sin_port = htons(9000);
    adresa.sin_addr.s_addr = htonl(INADDR_ANY);
    verifica(bind(srv, (sockaddr*)&adresa, sizeof adresa), "bind");
    verifica(listen(srv, 16), "listen");
    printf("ascult pe portul 9000\n");

    while (true) {
        int conn = accept(srv, nullptr, nullptr);
        verifica(conn, "accept");
        printf("client nou\n");

        std::string mesaj;
        while (primeste_mesaj(conn, mesaj)) {
            printf("  mesaj de %zu octeti\n", mesaj.size());
            for (char& c : mesaj) c = (char)toupper((unsigned char)c);
            if (!trimite_mesaj(conn, mesaj)) break;
        }
        close(conn);
        printf("client plecat\n");
    }
}
