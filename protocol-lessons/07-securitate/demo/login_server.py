#!/usr/bin/env python3
"""Server de "login" cu protocol text. Doua moduri:

    python3 login_server.py        -> port 9500, text in clar
    python3 login_server.py tls    -> port 9501, acelasi protocol, in tunel TLS
                                      (ruleaza intai ./fa_certificat.sh)

Protocolul: clientul trimite o linie "LOGIN <utilizator> <parola>\n",
serverul raspunde "OK\n" sau "REFUZAT\n". Atat.
"""
import socket
import ssl
import sys

CONTURI = {"cristi": "drona123"}
cu_tls = len(sys.argv) > 1 and sys.argv[1] == "tls"
port = 9501 if cu_tls else 9500

srv = socket.socket(socket.AF_INET, socket.SOCK_STREAM)
srv.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEADDR, 1)
srv.bind(("0.0.0.0", port))
srv.listen()

if cu_tls:
    context = ssl.SSLContext(ssl.PROTOCOL_TLS_SERVER)
    context.load_cert_chain("cert.pem", "cheie.pem")
print(f"ascult pe portul {port},", "cu TLS" if cu_tls else "TEXT IN CLAR")

while True:
    conn, _ = srv.accept()
    try:
        if cu_tls:
            conn = context.wrap_socket(conn, server_side=True)   # de aici totul e criptat
        linie = conn.recv(1024).decode().split()
        ok = len(linie) == 3 and linie[0] == "LOGIN" and CONTURI.get(linie[1]) == linie[2]
        print("  incercare:", linie[1] if len(linie) > 1 else "?", "->", "OK" if ok else "REFUZAT")
        conn.sendall(b"OK\n" if ok else b"REFUZAT\n")
    except (OSError, UnicodeDecodeError) as e:
        print("  conexiune stricata:", e)
    finally:
        conn.close()
