#!/bin/bash
sudo -iu "${1:?user}" sh -c 'whoami; echo "$HOME"; pwd'
