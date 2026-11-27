#!/bin/bash
if visudo -cf "${1:?fisier}" &>/dev/null; then
    echo valid
else
    echo invalid
    exit 1
fi
