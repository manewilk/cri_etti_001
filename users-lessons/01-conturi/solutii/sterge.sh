#!/bin/bash
u=${1:?user}
if id "$u" &>/dev/null; then
    sudo userdel -r "$u" 2>/dev/null    # 2>/dev/null: avertismentul despre mail spool
    echo "sters: $u"
else
    echo "nu exista: $u"
fi
