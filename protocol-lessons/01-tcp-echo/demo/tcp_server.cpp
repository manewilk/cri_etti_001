// Server TCP echo: trimite inapoi ce primeste, cu majuscule. Port 9000.
// Acelasi program ca tcp_server.py, cu aceleasi apeluri, in aceeasi ordine.
#include <arpa/inet.h>
#include <sys/socket.h>
#include <unistd.h>
#include <cctype>
#include <cstdio>
#include <cstdlib>

// Orice apel de retea poate esua. perror spune DE CE (ex: "bind: Address already in use").
static void verifica(long rezultat, const char* ce) {
    if (rezultat < 0) { perror(ce); exit(1); }
}

int main() {
    int srv = socket(AF_INET, SOCK_STREAM, 0);        // SOCK_STREAM = TCP
    verifica(srv, "socket");
    int da = 1;
    setsockopt(srv, SOL_SOCKET, SO_REUSEADDR, &da, sizeof da);

    sockaddr_in adresa{};                             // {} = toate campurile pe zero
    adresa.sin_family = AF_INET;
    adresa.sin_port = htons(9000);                    // host -> network byte order
    adresa.sin_addr.s_addr = htonl(INADDR_ANY);       // 0.0.0.0
    verifica(bind(srv, (sockaddr*)&adresa, sizeof adresa), "bind");
    verifica(listen(srv, 16), "listen");
    printf("ascult pe portul 9000\n");

    while (true) {
        int conn = accept(srv, nullptr, nullptr);     // se intoarce DUPA handshake
        verifica(conn, "accept");
        printf("client nou\n");

        char buf[1024];
        ssize_t n;
        while ((n = recv(conn, buf, sizeof buf, 0)) > 0) {   // 0 = clientul a inchis
            printf("  primit %zd octeti\n", n);
            for (ssize_t i = 0; i < n; i++) buf[i] = (char)toupper((unsigned char)buf[i]);
            send(conn, buf, (size_t)n, 0);
        }
        close(conn);
        printf("client plecat\n");
    }
}
