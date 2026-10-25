#!/bin/bash
trap 'echo; echo "am prins SIGINT (Ctrl+C); ies curat"; exit 130' INT
trap 'echo "SIGQUIT (Ctrl+\) ignorat; foloseste Ctrl+C"' QUIT
trap 'echo "EXIT: aici fac curatenie, orice s-ar fi intamplat"' EXIT
echo "PID $$; apasa Ctrl+C sau Ctrl+\\ ; sau: kill -INT $$ din alt terminal"
for i in {10..1}; do echo "  $i..."; sleep 1; done
echo "gata fara intrerupere"
