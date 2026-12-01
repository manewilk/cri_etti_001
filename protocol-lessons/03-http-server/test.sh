#!/bin/bash
source "$(dirname "$0")/../lib/test_lib.sh"
incepe_test "03 - Server HTTP: http_mini"

U=http://127.0.0.1:8081
cod()  { curl -s -m 3 -o /dev/null -w '%{http_code}' "$@"; }
body() { curl -s -m 3 "$@"; }

cere_program http_mini
for v in $(variante http_mini); do
    pregateste "$v" http_mini || continue
    porneste_server tcp 8081 "${CMD[@]}" || continue

    verifica_egal "[$v] GET / -> 200"                 "200"       "$(cod "$U/")"
    verifica_egal "[$v] GET / -> body"                "salut"     "$(body "$U/")"
    verifica_egal "[$v] GET /eco/drona -> 200"        "200"       "$(cod "$U/eco/drona")"
    verifica_egal "[$v] GET /eco/drona -> body"       "drona"     "$(body "$U/eco/drona")"
    verifica_egal "[$v] GET /altceva -> 404"          "404"       "$(cod "$U/altceva")"
    verifica_egal "[$v] GET /altceva -> body"         "nu exista" "$(body "$U/altceva")"
    verifica_egal "[$v] POST / -> 405"                "405"       "$(cod -X POST "$U/")"

    headere="$(curl -s -m 3 -D - -o /dev/null "$U/eco/abc" | tr -d '\r')"
    verifica_contine "[$v] Content-Length corect (abc + newline = 4)" "Content-Length: 4" "$headere"

    # Request-ul vine in doua bucati: serverul trebuie sa citeasca pana la linia goala.
    taiat="$(python3 - <<'EOF'
import socket, time
s = socket.create_connection(("127.0.0.1", 8081), timeout=3)
s.sendall(b"GET /eco/ta")
time.sleep(0.3)
s.sendall(b"iat HTTP/1.1\r\nHost: x\r\n\r\n")
r = b""
try:
    while d := s.recv(1024):
        r += d
except OSError:
    pass
print(r.decode(errors="replace").split("\r\n\r\n", 1)[-1].strip())
EOF
)"
    verifica_egal "[$v] request taiat in doua bucati" "taiat" "$taiat"
    opreste
done
sfarsit_test
