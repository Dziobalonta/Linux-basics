#!/bin/bash

echo "Wykonuje skrypt $0!"

# checking if all arguments are provided (we really need only the first one)
if [ $# -lt 1 ]; then
    echo "Nie podano słowa"
    while true; do
        read -p "Podaj słowo: " word
        if [ -n "$word" ]; then
            break
        else
            echo "Nie podano słowa"
        fi
    done
else 
    word=$1
fi

# Checking if word contains only letters or dots
if [[ $word  =~ ^[a-zA-Z.]+$ ]]; then
    echo "Format slowa jest poprawny!"
else
    echo "Format slowa jest niepoprawny!"
    exit 1
fi

# Adding start word symbol and and word symbol to the search pattern
pattern="^$word$"

# Searching for words in the dict file
echo "Wyszukiwanie \"$word\" w slowniku..."

grep -E "$pattern" ./lab_07_slownikpl.txt | 
while read match; 
do
    echo "Znalezione dopasowanie: $match"
done