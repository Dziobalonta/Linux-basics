#include <stdio.h>
#include <string.h>
#include <sys/types.h>
#include <sys/stat.h>
#include <dirent.h>  /* Changed from sys/dir.h */
#include <stdlib.h>

#define MAX_CHAR 200
 
int main(int argc, char **argv) {
  int t;
  struct dirent *e;  /* Changed from struct direct */
  DIR *d;
  struct stat s;
  char p[MAX_CHAR];
  const char *dir_path;

  /* Check if directory argument is provided */
  if (argc != 2) {
    dir_path = ".";
  } else {
    dir_path = argv[1];
  }

  d = opendir(dir_path);

  if (d == NULL) {  /* Check if opendir failed */
    perror("opendir");
    return 1;
  }
  
  while ((e = readdir(d)) != NULL) {
      printf("%ld %s", (long)e->d_ino, e->d_name);
      
      if (strcmp(e->d_name, ".") == 0 || strcmp(e->d_name, "..") == 0) {
        printf("\n");
      } else {
        /* Handle case when no argument is provided (dir_path = ".") */
        if (argc != 2) {
          snprintf(p, MAX_CHAR, "./%s", e->d_name);
        } else {
          snprintf(p, MAX_CHAR, "%s/%s", dir_path, e->d_name);
        }
        t = stat(p, &s); 
        if (t == 0 && S_ISDIR(s.st_mode))
          printf("/");
        printf("\n");
      }
  }
  closedir(d);
  return 0;
}