#!/bin/bash
echo "user=$(id -un) uid=$(id -u) gid=$(id -g) grupuri=$(id -G | wc -w | tr -d ' ')"
