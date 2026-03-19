#include <stdio.h>
#include <fcntl.h>
#include <unistd.h>
#include <sys/stat.h>
#include <string.h>
#include <stdlib.h>
 
#define BUFSIZE 1024
 
int main (int argc, char **argv) {
    int f1, f2, c, bytes_read, bytes_written, total_bytes = 0;
    char b[BUFSIZE], *n1, *n2;

    /* Sprawdzanie liczby argumentów (2 lub 3)*/
    if(argc < 3 || argc > 4) {
        printf("Program wymaga 2 lub 3 argumentów! Podana liczba argumentów: %d.\n", argc-1);
        printf("Użycie: %s <plik_źródłowy> <plik_docelowy> [liczba_bajtów]\n", argv[0]);
        printf("Jeśli nie podasz liczby bajtów, skopiowany zostanie cały plik.\n");
        return 1;
    }

    /* Ustalanie liczby bajtow do skopiowania*/
    if(argc == 4) {
        c = atoi(argv[3]);  /* Określona liczba bajtow */
        if(c <= 0) {
            printf("Błąd: Liczba bajtów musi być większa od 0!\n");
            return 1;
        }
    } else {
        c = -1;  /* Caly plik (-1 oznacza brak limitu) */
    }

    n1 = argv[1];
    n2 = argv[2];
 
    f1 = open(n1, O_RDONLY);
    if(f1 == -1) {
        printf("Błąd: Nie można otworzyć pliku %s\n", n1);
        perror("open");
        return 1;
    }

    f2 = open (n2, O_WRONLY | O_CREAT | O_TRUNC, 0600);
    if(f2 == -1) {
        printf("Błąd: Nie można otworzyć pliku %s\n", n2);
        perror("open");
        return 1;
    }

    /* Inicjalizacja bufora zerami */
    memset(b, 0, BUFSIZE);

    /* Kopiowanie pliku - cały plik lub określona liczba bajtów */
    if(c == -1) {
        /* Kopiowanie całego pliku */
        while((bytes_read = read(f1, b, BUFSIZE)) > 0) {
            if(bytes_read == -1) {
                printf("Błąd: Nie można przeczytać z pliku %s\n", n1);
                perror("read");
                close(f1);
                return 1;
            }

            bytes_written = write(f2, b, bytes_read);
            if(bytes_written == -1) {
                printf("Błąd: Nie można zapisać do pliku %s\n", n2);
                perror("write");
                close(f1);
                close(f2);
                return 1;
            }

            total_bytes += bytes_written;
            
            if(bytes_written != bytes_read) {
                printf("UWAGA: Zapisano tylko %d z %d bajtów\n", bytes_written, bytes_read);
            }
        }
        
        if(bytes_read == -1) {
            printf("Błąd podczas czytania pliku %s\n", n1);
            perror("read");
            close(f1);
            close(f2);
            return 1;
        }

        printf("%s: Skopiowano cały plik - %d bajtów z %s do %s\n",
               argv[0], total_bytes, n1, n2);
    } else {
        /* Kopiowanie określonej liczby bajtów */
        int bytes_to_read = (c < BUFSIZE) ? c : BUFSIZE;
        int remaining = c;

        while(remaining > 0) {
            int chunk = (remaining < BUFSIZE) ? remaining : BUFSIZE;
            
            bytes_read = read(f1, b, chunk);
            if(bytes_read == -1) {
                printf("Błąd: Nie można przeczytać z pliku %s\n", n1);
                perror("read");
                close(f1);
                close(f2);
                return 1;
            }
            
            if(bytes_read == 0) {
                printf("Osiągnięto koniec pliku po %d bajtach (żądano %d)\n", 
                       total_bytes, c);
                break;
            }

            bytes_written = write(f2, b, bytes_read);
            if(bytes_written == -1) {
                printf("Błąd: Nie można zapisać do pliku %s\n", n2);
                perror("write");
                close(f1);
                close(f2);
                return 1;
            }

            total_bytes += bytes_written;
            remaining -= bytes_written;
            
            if(bytes_written != bytes_read) {
                printf("UWAGA: Zapisano tylko %d z %d bajtów\n", bytes_written, bytes_read);
            }
        }

        printf("%s: Skopiowano %d bajtów z %s do %s\n",
               argv[0], total_bytes, n1, n2);
    }
 
    close(f1);
    close(f2);
 
    return 0;
}