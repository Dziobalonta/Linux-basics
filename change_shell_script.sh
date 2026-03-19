#!/bin/bash

# Tworzymy kopię zapasową pliku passwd
cp /etc/passwd /tmp/passwd.bak

# Modyfikujemy plik passwd i od razu wyświetlamy zmiany
sed -n '
# Dla linii zawierających /nonexistent (katalog domowy)
/\/nonexistent/ {
    # Zapisujemy oryginalną linię do bufora hold space
    h
    # Zamieniamy powłokę startową na /bin/tcsh
    s|:[^:]*$|:/bin/tcsh|
    # Wyświetlamy zmienioną linię z prefiksem > 
    s/^/> /p
    # Przywracamy oryginalną linię z bufora hold space
    x
    # Wyświetlamy oryginalną linię z prefiksem <
    s/^/< /p
    # Kontynuujemy przetwarzanie
    b
}
# Wyświetlamy wszystkie pozostałe linie bez modyfikacji
p
' /tmp/passwd.bak > /tmp/passwd.changes

# Faktyczna modyfikacja pliku passwd
# Uwaga: W prawdziwym skrypcie należałoby użyć uprawnień roota (sudo)
sed -i '/\/nonexistent/ s|:[^:]*$|:/bin/tcsh|' /tmp/passwd.bak

# Wyświetlamy zmiany
cat /tmp/passwd.changes

# Przeniesienie zmodyfikowanego pliku (w prawdziwym skrypcie z sudo)
# sudo mv /tmp/passwd.bak /etc/passwd

echo -e "\nUwaga: Ten skrypt wyświetla tylko symulację zmian."
echo "Aby faktycznie zastosować zmiany, należy uruchomić skrypt z uprawnieniami roota"
echo "i odkomentować linię przenoszącą plik."