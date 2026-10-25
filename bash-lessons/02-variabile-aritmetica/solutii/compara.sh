#!/bin/bash
if [[ "$1" == "$2" ]]; then echo "text: egal"; else echo "text: diferit"; fi
if (( $1 == $2 ));     then echo "numeric: egal"; else echo "numeric: diferit"; fi
