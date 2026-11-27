#!/bin/bash
f=${1:?fisier}; text=${2:?text}
printf '%s\n' "$text" | sudo tee "$f" >/dev/null
