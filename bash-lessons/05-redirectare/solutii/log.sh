#!/bin/bash
mkdir -p iesire
echo "$(date '+%F %T') $*" | tee -a iesire/jurnal.log
