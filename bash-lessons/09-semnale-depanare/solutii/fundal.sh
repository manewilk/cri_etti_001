#!/bin/bash
sleep 30 &
pid=$!
echo "pornit: $pid"
kill "$pid"
wait "$pid" 2>/dev/null
echo "oprit"
