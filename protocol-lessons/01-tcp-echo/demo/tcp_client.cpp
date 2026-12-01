// Client TCP: trimite un mesaj si afiseaza raspunsul.
//   ./bin/tcp_client                      -> "salut" la 127.0.0.1:9000
//   ./bin/tcp_client "alt mesaj"
//   ./bin/tcp_client "mesaj" 172.18.0.3
#include <arpa/inet.h>
#include <sys/socket.h>
#include <unistd.h>
#include <cstdio>
#include <cstdlib>
#include <string>

static void verifica(long rezultat, const char* ce) {
    if (rezultat < 0) { perror(ce); exit(1); }
}

int main(int argc, char** argv) {
    std::string mesaj = argc > 1 ? argv[1] : "salut";
    const char* host  = argc > 2 ? argv[2] : "127.0.0.1";

    int s = socket(AF_INET, SOCK_STREAM, 0);
    verifica(s, "socket");

    sockaddr_in adresa{};
    adresa.sin_family = AF_INET;
    adresa.sin_port = htons(9000);
    if (inet_pton(AF_INET, host, &adresa.sin_addr) != 1) {   // text -> 4 octeti
        fprintf(stderr, "adresa IP invalida: %s\n", host);
        return 1;
    }
    verifica(connect(s, (sockaddr*)&adresa, sizeof adresa), "connect");   // handshake

    verifica(send(s, mesaj.data(), mesaj.size(), 0), "send");

    char buf[1024];
    ssize_t n = recv(s, buf, sizeof buf, 0);
    verifica(n, "recv");
    printf("raspuns: %.*s\n", (int)n, buf);

    close(s);                                                // pleaca FIN
}
