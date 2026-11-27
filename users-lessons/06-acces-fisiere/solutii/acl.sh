#!/bin/bash
setfacl -m "u:${2:?user}:r" "${1:?fisier}"
