#!/usr/bin/env python3
"""Server HTTP pe portul 8081, scris direct peste socket (fara http.server).

    GET /            -> 200, corp "salut\n"
    GET /eco/<text>  -> 200, corp "<text>\n"
    GET altceva      -> 404, corp "nu exista\n"
    alta metoda      -> 405, corp "doar GET\n"
"""
import socket


def citeste_antete(conn) -> str:
    cerere = b""
    while b"\r\n\r\n" not in cerere and len(cerere) < 8192:
        bucata = conn.recv(1024)
        if not bucata:
            break
        cerere += bucata
    return cerere.decode(errors="replace")


def raspunde(conn, stare: str, corp: str):
    corp_octeti = corp.encode()
    antete = (
        f"HTTP/1.1 {stare}\r\n"
        "Content-Type: text/plain; charset=utf-8\r\n"
        f"Content-Length: {len(corp_octeti)}\r\n"
        "Connection: close\r\n"
        "\r\n"
    )
    conn.sendall(antete.encode() + corp_octeti)


srv = socket.socket(socket.AF_INET, socket.SOCK_STREAM)
srv.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEADDR, 1)
srv.bind(("0.0.0.0", 8081))
srv.listen()

while True:
    conn, _ = srv.accept()
    with conn:
        cuvinte = citeste_antete(conn).split()
        metoda = cuvinte[0] if len(cuvinte) > 0 else ""
        cale = cuvinte[1] if len(cuvinte) > 1 else ""

        if metoda != "GET":
            raspunde(conn, "405 Method Not Allowed", "doar GET\n")
        elif cale == "/":
            raspunde(conn, "200 OK", "salut\n")
        elif cale.startswith("/eco/"):
            raspunde(conn, "200 OK", cale[len("/eco/"):] + "\n")
        else:
            raspunde(conn, "404 Not Found", "nu exista\n")
