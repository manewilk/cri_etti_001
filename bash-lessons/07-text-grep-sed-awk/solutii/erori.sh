#!/bin/bash
awk '{print $3}' "$1" | sort | uniq -c | sort -rn | awk '{print $2, $1}'
