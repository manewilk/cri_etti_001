// Server UDP echo: trimite inapoi ce primeste, cu majuscule. Port 9001.
// Fara listen, fara accept: un singur socket vorbeste cu toti clientii.
#include <arpa/inet.h>
#include <sys/socket.h>
#include <unistd.h>
#include <cctype>
#include <cstdio>
#include <cstdlib>

static void verifica(long rezultat, const char* ce) {
    if (rezultat < 0) { perror(ce); exit(1); }
}

int main() {
    int s = socket(AF_INET, SOCK_DGRAM, 0);           // SOCK_DGRAM = UDP
    verifica(s, "socket");

    sockaddr_in adresa{};
    adresa.sin_family = AF_INET;
    adresa.sin_port = htons(9001);
    adresa.sin_addr.s_addr = htonl(INADDR_ANY);
    verifica(bind(s, (sockaddr*)&adresa, sizeof adresa), "bind");
    printf("ascult pe portul UDP 9001\n");

    while (true) {
        char buf[1024];
        sockaddr_in client{};
        socklen_t lungime = sizeof client;
        // recvfrom completeaza "client" cu adresa si portul expeditorului
        ssize_t n = recvfrom(s, buf, sizeof buf, 0, (sockaddr*)&client, &lungime);
        verifica(n, "recvfrom");

        char ip[INET_ADDRSTRLEN];
        inet_ntop(AF_INET, &client.sin_addr, ip, sizeof ip);
        printf("%s:%d  %zd octeti\n", ip, ntohs(client.sin_port), n);

        for (ssize_t i = 0; i < n; i++) buf[i] = (char)toupper((unsigned char)buf[i]);
        sendto(s, buf, (size_t)n, 0, (sockaddr*)&client, lungime);
    }
}
