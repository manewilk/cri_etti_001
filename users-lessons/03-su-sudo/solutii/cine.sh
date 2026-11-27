#!/bin/bash
echo "efectiv: $(id -un)"
echo "chemat_de: ${SUDO_USER:-$(id -un)}"
if [[ -n ${SUDO_USER:-} ]]; then echo "prin_sudo: da"; else echo "prin_sudo: nu"; fi
