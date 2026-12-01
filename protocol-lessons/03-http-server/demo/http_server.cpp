// Server HTTP minimal, fara nicio biblioteca. Port 8080.
// Face de mana ce facea CherryPy pentru tine: citeste textul cererii,
// gaseste metoda si calea, scrie textul raspunsului.
#include <arpa/inet.h>
#include <sys/socket.h>
#include <unistd.h>
#include <cstdio>
#include <cstdlib>
#include <sstream>
#include <string>

static void verifica(long rezultat, const char* ce) {
    if (rezultat < 0) { perror(ce); exit(1); }
}

// Framing-ul din HTTP: antetele se termina cu o linie goala, adica "\r\n\r\n".
// Citim pana o vedem (lectia 02: un singur recv nu garanteaza cererea intreaga).
static std::string citeste_antete(int conn) {
    std::string cerere;
    char buf[1024];
    while (cerere.find("\r\n\r\n") == std::string::npos && cerere.size() < 8192) {
        ssize_t n = recv(conn, buf, sizeof buf, 0);
        if (n <= 0) break;
        cerere.append(buf, (size_t)n);
    }
    return cerere;
}

static void raspunde(int conn, const std::string& stare, const std::string& corp) {
    std::string r = "HTTP/1.1 " + stare + "\r\n"
                    "Content-Type: text/plain; charset=utf-8\r\n"
                    "Content-Length: " + std::to_string(corp.size()) + "\r\n"
                    "Connection: close\r\n"
                    "\r\n" + corp;
    send(conn, r.data(), r.size(), 0);
}

int main() {
    int srv = socket(AF_INET, SOCK_STREAM, 0);
    verifica(srv, "socket");
    int da = 1;
    setsockopt(srv, SOL_SOCKET, SO_REUSEADDR, &da, sizeof da);

    sockaddr_in adresa{};
    adresa.sin_family = AF_INET;
    adresa.sin_port = htons(8080);
    adresa.sin_addr.s_addr = htonl(INADDR_ANY);
    verifica(bind(srv, (sockaddr*)&adresa, sizeof adresa), "bind");
    verifica(listen(srv, 16), "listen");
    printf("ascult pe http://0.0.0.0:8080\n");

    while (true) {
        int conn = accept(srv, nullptr, nullptr);
        verifica(conn, "accept");

        std::string cerere = citeste_antete(conn);
        printf("--- cerere ---\n%s", cerere.c_str());

        // Prima linie: "GET /cale HTTP/1.1" -> trei cuvinte despartite prin spatiu
        std::string metoda, cale, versiune;
        std::istringstream(cerere) >> metoda >> cale >> versiune;

        if (cale == "/") {
            raspunde(conn, "200 OK", "salut din C++\n");
        } else {
            raspunde(conn, "404 Not Found", "nu exista: " + cale + "\n");
        }
        close(conn);
    }
}
