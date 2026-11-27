#!/bin/bash
n=${1:?nume}
id "$n" &>/dev/null || sudo useradd -r -M -s /usr/sbin/nologin "$n"
