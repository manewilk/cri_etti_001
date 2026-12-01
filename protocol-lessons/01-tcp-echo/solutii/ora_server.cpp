// Server de ora, port 9100: trimite "HH:MM:SS\n" si inchide conexiunea.
#include <arpa/inet.h>
#include <sys/socket.h>
#include <unistd.h>
#include <cstdio>
#include <cstdlib>
#include <ctime>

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
    adresa.sin_port = htons(9100);
    adresa.sin_addr.s_addr = htonl(INADDR_ANY);
    verifica(bind(srv, (sockaddr*)&adresa, sizeof adresa), "bind");
    verifica(listen(srv, 16), "listen");

    while (true) {
        int conn = accept(srv, nullptr, nullptr);
        verifica(conn, "accept");

        time_t acum = time(nullptr);
        char text[16];
        size_t n = strftime(text, sizeof text, "%H:%M:%S\n", localtime(&acum));
        send(conn, text, n, 0);
        close(conn);    // asa afla clientul ca mesajul s-a terminat
    }
}
