// ping peste UDP: trimite N datagrame la un server echo si numara raspunsurile.
//   ./udp_ping PORT [N]      (implicit N = 10, host 127.0.0.1)
// Un raspuns conteaza doar daca are numarul de secventa tocmai trimis;
// daca nu vine in 300 ms, e pierdut.
// Ultima linie afisata: trimise=N primite=M pierdute=K
#include <arpa/inet.h>
#include <sys/socket.h>
#include <sys/time.h>
#include <unistd.h>
#include <chrono>
#include <cstdio>
#include <cstdlib>
#include <string>

static void verifica(long rezultat, const char* ce) {
    if (rezultat < 0) { perror(ce); exit(1); }
}

int main(int argc, char** argv) {
    if (argc < 2) { fprintf(stderr, "folosire: %s PORT [N]\n", argv[0]); return 1; }
    int port = atoi(argv[1]);
    int n = argc > 2 ? atoi(argv[2]) : 10;

    int s = socket(AF_INET, SOCK_DGRAM, 0);
    verifica(s, "socket");
    timeval asteptare{0, 300'000};                    // 300 ms
    setsockopt(s, SOL_SOCKET, SO_RCVTIMEO, &asteptare, sizeof asteptare);

    sockaddr_in server{};
    server.sin_family = AF_INET;
    server.sin_port = htons((uint16_t)port);
    inet_pton(AF_INET, "127.0.0.1", &server.sin_addr);

    int primite = 0;
    for (int i = 1; i <= n; i++) {
        std::string mesaj = "ping " + std::to_string(i);
        auto start = std::chrono::steady_clock::now();
        verifica(sendto(s, mesaj.data(), mesaj.size(), 0, (sockaddr*)&server, sizeof server), "sendto");

        bool sosit = false;
        char buf[1024];
        while (true) {
            ssize_t k = recvfrom(s, buf, sizeof buf, 0, nullptr, nullptr);
            if (k < 0) break;                                    // timeout
            if (std::string(buf, (size_t)k) == mesaj) { sosit = true; break; }
            // altfel: raspuns intarziat la un ping vechi, il ignoram
        }

        if (sosit) {
            std::chrono::duration<double, std::milli> rtt = std::chrono::steady_clock::now() - start;
            primite++;
            printf("seq=%d rtt=%.2f ms\n", i, rtt.count());
        } else {
            printf("seq=%d pierdut\n", i);
        }
    }
    printf("trimise=%d primite=%d pierdute=%d\n", n, primite, n - primite);
    close(s);
}
