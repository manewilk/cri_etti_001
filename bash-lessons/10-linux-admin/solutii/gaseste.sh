#!/bin/bash
d=${1:?dau un folder}
find "$d" -type f -name '*.log' -size +100c -printf '%f\n' | sort
