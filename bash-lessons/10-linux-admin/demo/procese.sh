#!/bin/bash
echo "scriptul: PID=$$ parinte PPID=$PPID"
echo "--- arborele de procese:"
pstree -p 2>/dev/null | head -10 || ps -ef | head -10
echo "--- pornesc 3 sleep in fundal:"
sleep 300 & sleep 300 & sleep 300 &
sleep 0.2
ps -o pid,ppid,stat,etime,cmd -C sleep
echo "--- ii opresc cu pkill:"
pkill -f 'sleep 300'; sleep 0.2
pgrep -c -f 'sleep 300' || echo "niciun sleep ramas"
echo "--- /proc: informatii despre acest proces:"
cat /proc/$$/status | head -6
