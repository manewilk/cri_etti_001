// Server pe portul 9200. Protocol: un mesaj = o linie terminata cu "\n".
// Pentru fiecare linie raspunde "OK <numarul de octeti din linie>\n".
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
    int srv = socket(AF_INET, SOCK_STREAM, 0);
    verifica(srv, "socket");
    int da = 1;
    setsockopt(srv, SOL_SOCKET, SO_REUSEADDR, &da, sizeof da);

    sockaddr_in adresa{};
    adresa.sin_family = AF_INET;
    adresa.sin_port = htons(9200);
    adresa.sin_addr.s_addr = htonl(INADDR_ANY);
    verifica(bind(srv, (sockaddr*)&adresa, sizeof adresa), "bind");
    verifica(listen(srv, 16), "listen");

    while (true) {
        int conn = accept(srv, nullptr, nullptr);
        verifica(conn, "accept");

        std::string rest;                       // octeti primiti, inca neprocesati
        char buf[1024];
        ssize_t n;
        while ((n = recv(conn, buf, sizeof buf, 0)) > 0) {
            rest.append(buf, (size_t)n);
            size_t poz;
            while ((poz = rest.find('\n')) != std::string::npos) {   // 0, 1 sau mai multe linii
                std::string raspuns = "OK " + std::to_string(poz) + "\n";
                send(conn, raspuns.data(), raspuns.size(), 0);
                rest.erase(0, poz + 1);
            }
            // ce a ramas in "rest" e o linie incompleta: asteptam continuarea
        }
        close(conn);
    }
}
