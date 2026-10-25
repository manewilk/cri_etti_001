#!/bin/bash
fara_local() { x=7; y=8; }
cu_local()   { local x=70; y=80; }   # x local, y global!
x=1; y=2
echo "inainte:      x=$x y=$y"
fara_local
echo "fara_local:   x=$x y=$y   (ambele suprascrise)"
x=1; y=2
cu_local
echo "cu_local:     x=$x y=$y   (x protejat de local, y suprascris)"
