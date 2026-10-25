#!/bin/bash
x=${1:-01}
y=${2:-1}
echo "Compar '$x' cu '$y'"
if [ "$x" == "$y" ]; then echo "[ == ]   : egal (ca text)";    else echo "[ == ]   : diferit (ca text)"; fi
if [ "$x" -eq "$y" ]; then echo "[ -eq ]  : egal (numeric)";   else echo "[ -eq ]  : diferit (numeric)"; fi
if (( x == y ));      then echo "(( == )) : egal (numeric)";   else echo "(( == )) : diferit (numeric)"; fi
if [[ $x > $y ]];     then echo "[[ > ]]  : '$x' > '$y' ca TEXT (alfabetic)"; else echo "[[ > ]]  : '$x' nu e > '$y' ca text"; fi
if (( x > y ));       then echo "(( > ))  : $x > $y numeric";  else echo "(( > ))  : $x nu e > $y numeric"; fi
