// Client UDP: trimite o datagrama si asteapta raspunsul cel mult 2 secunde.
//   ./bin/udp_client              -> trimite "salut" la 127.0.0.1:9001
//   ./bin/udp_client "alt mesaj"
#include <arpa/inet.h>
#include <sys/socket.h>
#include <sys/time.h>
#include <unistd.h>
#include <cstdio>
#include <cstdlib>
#include <string>

static void verifica(long rezultat, const char* ce) {
    if (rezultat < 0) { perror(ce); exit(1); }
}

int main(int argc, char** argv) {
    std::string mesaj = argc > 1 ? argv[1] : "salut";

    int s = socket(AF_INET, SOCK_DGRAM, 0);
    verifica(s, "socket");

    timeval asteptare{2, 0};                          // 2 secunde, 0 microsecunde
    setsockopt(s, SOL_SOCKET, SO_RCVTIMEO, &asteptare, sizeof asteptare);

    sockaddr_in server{};
    server.sin_family = AF_INET;
    server.sin_port = htons(9001);
    inet_pton(AF_INET, "127.0.0.1", &server.sin_addr);

    // Nu exista connect: fiecare datagrama isi poarta singura adresa de destinatie.
    verifica(sendto(s, mesaj.data(), mesaj.size(), 0, (sockaddr*)&server, sizeof server), "sendto");
    printf("am trimis 1 datagrama\n");

    char buf[1024];
    ssize_t n = recvfrom(s, buf, sizeof buf, 0, nullptr, nullptr);
    if (n < 0) {
        printf("niciun raspuns in 2 secunde (pierdut? server oprit? nu ai de unde sti)\n");
        return 1;
    }
    printf("raspuns: %.*s\n", (int)n, buf);
    close(s);
}
