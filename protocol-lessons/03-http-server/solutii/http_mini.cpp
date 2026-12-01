// Server HTTP pe portul 8081 cu trei reguli:
//   GET /            -> 200, body "salut\n"
//   GET /eco/<text>  -> 200, body "<text>\n"
//   GET altceva      -> 404, body "nu exista\n"
//   alta method      -> 405, body "doar GET\n"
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

static std::string citeste_headere(int conn) {
    std::string request;
    char buf[1024];
    while (request.find("\r\n\r\n") == std::string::npos && request.size() < 8192) {
        ssize_t n = recv(conn, buf, sizeof buf, 0);
        if (n <= 0) break;
        request.append(buf, (size_t)n);
    }
    return request;
}

static void raspunde(int conn, const std::string& status, const std::string& body) {
    std::string r = "HTTP/1.1 " + status + "\r\n"
                    "Content-Type: text/plain; charset=utf-8\r\n"
                    "Content-Length: " + std::to_string(body.size()) + "\r\n"
                    "Connection: close\r\n"
                    "\r\n" + body;
    send(conn, r.data(), r.size(), 0);
}

int main() {
    int srv = socket(AF_INET, SOCK_STREAM, 0);
    verifica(srv, "socket");
    int da = 1;
    setsockopt(srv, SOL_SOCKET, SO_REUSEADDR, &da, sizeof da);

    sockaddr_in adresa{};
    adresa.sin_family = AF_INET;
    adresa.sin_port = htons(8081);
    adresa.sin_addr.s_addr = htonl(INADDR_ANY);
    verifica(bind(srv, (sockaddr*)&adresa, sizeof adresa), "bind");
    verifica(listen(srv, 16), "listen");

    const std::string prefix = "/eco/";
    while (true) {
        int conn = accept(srv, nullptr, nullptr);
        verifica(conn, "accept");

        std::string method, path, version;
        std::istringstream(citeste_headere(conn)) >> method >> path >> version;

        if (method != "GET") {
            raspunde(conn, "405 Method Not Allowed", "doar GET\n");
        } else if (path == "/") {
            raspunde(conn, "200 OK", "salut\n");
        } else if (path.compare(0, prefix.size(), prefix) == 0) {
            raspunde(conn, "200 OK", path.substr(prefix.size()) + "\n");
        } else {
            raspunde(conn, "404 Not Found", "nu exista\n");
        }
        close(conn);
    }
}
