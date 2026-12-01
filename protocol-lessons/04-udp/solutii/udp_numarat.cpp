// Server UDP pe portul 9300: raspunde la fiecare datagrama cu "<n>:<continut>",
// unde n e numarul de ordine al datagramei (1, 2, 3...) de la pornirea serverului.
#include <arpa/inet.h>
#include <sys/socket.h>
#include <unistd.h>
#include <cstdio>
#include <cstdlib>
#include <string>

static void verifica(long rezultat, const char* ce) {
    if (rezultat < 0) { perror(ce); exit(1); }
}

int main() {
    int s = socket(AF_INET, SOCK_DGRAM, 0);
    verifica(s, "socket");

    sockaddr_in adresa{};
    adresa.sin_family = AF_INET;
    adresa.sin_port = htons(9300);
    adresa.sin_addr.s_addr = htonl(INADDR_ANY);
    verifica(bind(s, (sockaddr*)&adresa, sizeof adresa), "bind");

    int nr = 0;
    while (true) {
        char buf[1024];
        sockaddr_in client{};
        socklen_t lungime = sizeof client;
        ssize_t n = recvfrom(s, buf, sizeof buf, 0, (sockaddr*)&client, &lungime);
        verifica(n, "recvfrom");

        nr++;
        std::string raspuns = std::to_string(nr) + ":" + std::string(buf, (size_t)n);
        sendto(s, raspuns.data(), raspuns.size(), 0, (sockaddr*)&client, lungime);
    }
}
