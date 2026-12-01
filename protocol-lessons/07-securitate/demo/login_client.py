#!/usr/bin/env python3
"""Client pentru login_server.py.

    python3 login_client.py                      -> text in clar, port 9500
    python3 login_client.py tls                  -> TLS, port 9501
    python3 login_client.py tls cristi altaparola
"""
import socket
import ssl
import sys

cu_tls = len(sys.argv) > 1 and sys.argv[1] == "tls"
argumente = sys.argv[2:] if cu_tls else sys.argv[1:]
utilizator = argumente[0] if len(argumente) > 0 else "cristi"
parola = argumente[1] if len(argumente) > 1 else "drona123"

s = socket.create_connection(("localhost", 9501 if cu_tls else 9500))
if cu_tls:
    # Clientul are incredere DOAR in certificatul nostru. Daca altcineva se da
    # drept server, verificarea esueaza si parola nu mai pleaca.
    context = ssl.create_default_context(cafile="cert.pem")
    s = context.wrap_socket(s, server_hostname="localhost")
    print("tunel TLS:", s.version(), s.cipher()[0])

s.sendall(f"LOGIN {utilizator} {parola}\n".encode())
print("raspuns:", s.recv(1024).decode().strip())
s.close()
