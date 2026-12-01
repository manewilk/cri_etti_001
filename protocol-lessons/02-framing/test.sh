#!/bin/bash
source "$(dirname "$0")/../lib/test_lib.sh"
incepe_test "02 - Framing: linii_server"

# Client de test: trimite bucatile primite ca argumente, cu pauza intre ele,
# apoi afiseaza tot ce a raspuns serverul.
client() {
    python3 - "$@" <<'EOF'
import socket, sys, time
s = socket.create_connection(("127.0.0.1", 9200), timeout=3)
for bucata in sys.argv[1:]:
    s.sendall(bucata.encode().decode("unicode_escape").encode())
    time.sleep(0.3)
s.shutdown(socket.SHUT_WR)
raspuns = b""
try:
    while data := s.recv(1024):
        raspuns += data
except socket.timeout:
    pass
print(raspuns.decode().replace("\n", "|"))
EOF
}

cere_program linii_server
for v in $(variante linii_server); do
    pregateste "$v" linii_server || continue
    porneste_server tcp 9200 "${CMD[@]}" || continue

    verifica_egal "[$v] o linie"                           "OK 5|"           "$(client 'salut\n')"
    verifica_egal "[$v] doua linii lipite intr-un send"    "OK 2|OK 3|"      "$(client 'ab\ncde\n')"
    verifica_egal "[$v] o linie taiata in doua send-uri"   "OK 4|"           "$(client 'ef' 'gh\n')"
    verifica_egal "[$v] lipit si taiat in acelasi timp"    "OK 1|OK 2|OK 3|" "$(client 'a\nbb\ncc' 'c\n')"
    verifica_egal "[$v] linie goala"                       "OK 0|"           "$(client '\n')"
    opreste
done
sfarsit_test
