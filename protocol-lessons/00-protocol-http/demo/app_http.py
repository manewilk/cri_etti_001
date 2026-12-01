#!/usr/bin/env python3
"""Aplicatie HTTP minimala, pe portul 8080.

Joaca rolul aplicatiei CherryPy din sedinta trecuta: un framework care
vorbeste HTTP in locul tau. Foloseste doar biblioteca standard, deci merge
in container fara nimic instalat. Daca ai aplicatia ta CherryPy, o poti
folosi pe ea in loc (schimba portul in comenzile din README).
"""
from http.server import BaseHTTPRequestHandler, HTTPServer


class App(BaseHTTPRequestHandler):
    def do_GET(self):
        body = f"Salut! Ai cerut path-ul {self.path}\n".encode()
        self.send_response(200)
        self.send_header("Content-Type", "text/plain; charset=utf-8")
        self.send_header("Content-Length", str(len(body)))
        self.end_headers()
        self.wfile.write(body)


print("ascult pe http://0.0.0.0:8080  (Ctrl+C ca sa opresti)")
HTTPServer(("0.0.0.0", 8080), App).serve_forever()
