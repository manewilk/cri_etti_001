#!/usr/bin/env python3
"""Server HTTP pe portul 8081, scris direct peste socket (fara http.server).

    GET /            -> 200, body "salut\n"
    GET /eco/<text>  -> 200, body "<text>\n"
    GET altceva      -> 404, body "nu exista\n"
    alta method      -> 405, body "doar GET\n"
"""
import socket


def citeste_headere(conn) -> str:
    request = b""
    while b"\r\n\r\n" not in request and len(request) < 8192:
        bucata = conn.recv(1024)
        if not bucata:
            break
        request += bucata
    return request.decode(errors="replace")


def raspunde(conn, status: str, body: str):
    body_octeti = body.encode()
    headere = (
        f"HTTP/1.1 {status}\r\n"
        "Content-Type: text/plain; charset=utf-8\r\n"
        f"Content-Length: {len(body_octeti)}\r\n"
        "Connection: close\r\n"
        "\r\n"
    )
    conn.sendall(headere.encode() + body_octeti)


srv = socket.socket(socket.AF_INET, socket.SOCK_STREAM)
srv.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEADDR, 1)
srv.bind(("0.0.0.0", 8081))
srv.listen()

while True:
    conn, _ = srv.accept()
    with conn:
        cuvinte = citeste_headere(conn).split()
        method = cuvinte[0] if len(cuvinte) > 0 else ""
        path = cuvinte[1] if len(cuvinte) > 1 else ""

        if method != "GET":
            raspunde(conn, "405 Method Not Allowed", "doar GET\n")
        elif path == "/":
            raspunde(conn, "200 OK", "salut\n")
        elif path.startswith("/eco/"):
            raspunde(conn, "200 OK", path[len("/eco/"):] + "\n")
        else:
            raspunde(conn, "404 Not Found", "nu exista\n")
