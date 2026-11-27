#!/bin/bash
find "${1:?folder}" -type f -perm -4000 | sort
