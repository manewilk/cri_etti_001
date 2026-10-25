#!/bin/bash
n=5
((n++))
echo "n dupa n++        = $n"
((n = 2 ** 3 + 5))
echo "2**3 + 5          = $n"
echo "n / 4 (intreg)    = $((n / 4))"
echo "n % 4 (rest)      = $((n % 4))"
echo "n ^ 4 (XOR, nu putere!) = $((n ^ 4))"
echo "n | 4 (OR pe biti)      = $((n | 4))"
echo "n & 4 (AND pe biti)     = $((n & 4))"
echo "cu zecimale, prin bc: $(echo "$n / 4" | bc -l)"
