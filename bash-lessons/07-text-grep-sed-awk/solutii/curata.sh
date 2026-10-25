#!/bin/bash
sed -e '/^[[:space:]]*$/d' -e 's/, */,/g' "$1"
