#!/bin/bash
# Genereaza o pereche cheie privata + certificat auto-semnat pentru "localhost".
#   cheie.pem -> SECRETA, ramane pe server
#   cert.pem  -> publica, o primeste oricine vrea sa verifice serverul
# Valabil 30 de zile. Fisierele *.pem sunt in .gitignore: cheile nu intra in git.
set -euo pipefail
cd "$(dirname "$0")"

openssl req -x509 -newkey rsa:2048 -nodes \
    -keyout cheie.pem -out cert.pem -days 30 \
    -subj "/CN=localhost" -addext "subjectAltName=DNS:localhost" 2>/dev/null

chmod 600 cheie.pem
echo "am creat cheie.pem (secreta) si cert.pem (publica)"
openssl x509 -in cert.pem -noout -subject -dates
