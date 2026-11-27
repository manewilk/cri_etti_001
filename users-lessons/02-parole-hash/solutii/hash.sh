#!/bin/bash
openssl passwd -6 -salt "${2:?sare}" "${1:?parola}"
