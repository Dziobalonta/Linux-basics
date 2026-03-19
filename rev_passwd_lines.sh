#!/bin/bash

# Skrypt wykorzystujący sed do wyświetlenia linii pliku /etc/passwd w odwrotnej kolejności

# Wykorzystujemy mechanizm sed do wczytania całego pliku do pamięci,
# a następnie wypisania go w odwrotnej kolejności

sed -n '
# Wczytujemy każdą linię do bufora pattern space
1!G
# W pierwszej linii inicjalizujemy bufor hold space jako pusty
h
# Dla kolejnych linii zamieniamy pattern space z hold space
# co powoduje dodanie bieżącej linii na początek bufora hold space
$!d
# Na ostatniej linii wypisujemy całą zawartość bufora
$p
' /etc/passwd

# Alternatywna, krótsza wersja tego samego skryptu:
# sed -n '1!G;h;$!d;$p' /etc/passwd