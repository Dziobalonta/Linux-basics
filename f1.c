#include <stdio.h>
#include <fcntl.h>
#include <unistd.h>
#include <string.h>
 
#define BUFSIZE 1024
 
int main (int argc, char **argv) {
    int f1, c, bytes_read;
    char b[BUFSIZE], *n1;
 
    c = 10;

    if(argc > 2 || argc == 1) {
        printf("Program przyjmuje jeden argument! Podana liczba argumentów: %d.\n",argc-1);
        return 1;
    }

    n1 = argv[1];
 
    f1 = open (n1, O_RDONLY);
    if(f1 == -1) {
        printf("Błąd: Nie można otworzyć pliku %s \n", n1);
        perror("open");
        return 1;
    }

    /* Inicjalizacja bufora zerami (rozwiązanie problemu "śmieci") */
    memset(b, 0, BUFSIZE);

    bytes_read = read (f1, b, c);
    if(bytes_read == -1) {
        printf("Błąd: Nie można przeczytać z pliku %s \n", n1);
        perror("read");
        close(f1);
        return 1;
    }

    printf("%s: Przeczytano %d znaków z pliku %s: \"%s\"\n",
	   argv[0], bytes_read, n1, b);
    close(f1);
 
    return(0);
}