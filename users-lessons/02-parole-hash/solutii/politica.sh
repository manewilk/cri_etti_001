#!/bin/bash
sudo chage -M 90 -m 1 -W 14 "${1:?user}"
