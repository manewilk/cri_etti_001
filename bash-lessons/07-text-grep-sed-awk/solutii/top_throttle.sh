#!/bin/bash
sed 1d "$1" | sort -t, -k2 -nr | head -3
