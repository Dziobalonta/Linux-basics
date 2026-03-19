#!/bin/bash

# No arguments provided
if [ $# -eq 0 ]; then
    echo "Usage: $0 a b c"
    echo "Where: ax² + bx + c = 0"
    exit 1
fi

a="$1"
b="$2"
c="$3"

#  Check if a is not zero
if [ "$a" -eq 0 ]; then
    echo "Error: "a" cannot be zero."
    exit 1
fi 

# Calculate delta
delta=$(echo "scale=5; $b * $b - 4 * $a * $c" | bc)

echo "△ = $delta"

# Check for any roots
delta_check=$(echo "$delta < 0" | bc)

if [ "$delta_check" -eq 1 ]; then
    echo "No real roots!"
    exit 0
fi

# calculate nesessary values
sqrt_delta=$(echo "scale=5; sqrt($delta)" | bc -l) # -l = load math library

x1=$(echo "scale=5; (-1 * $b + $sqrt_delta) / (2* $a)" | bc)
x2=$(echo "scale=5; (-1 * $b - $sqrt_delta) / (2* $a)" | bc)

# Check for one root
if [ "$delta" -eq 0 ]; then
    echo "One root: x = $x1"
else 
    printf "Two roots: x₁ = %.5f, x₂ = %.5f\n" "$x1" "$x2"

fi