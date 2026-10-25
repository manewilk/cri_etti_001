#!/bin/bash
d=${1:?dau un folder}
tar czf "$d/arhiva.tar.gz" -C "$d" date
tar tzf "$d/arhiva.tar.gz" | grep -v '/$' | wc -l | tr -d ' '
