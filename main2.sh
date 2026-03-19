#!/bin/bash

# Zakładamy, że słownik jest w pliku słownikowym w formacie: "słowo [tab] definicja"
DICT_FILE="words_with_defs.txt"

# Funkcja do losowego wyboru słowa ze słownika
random_keyword() {
  local array_name=$1
  local array_length=$(eval "echo \${#$array_name[@]}")
  
  if [ $array_length -eq 0 ]; then
    echo "Error: Array is empty"
    return 1
  fi
  
  local random_index=$(( RANDOM % array_length ))
  local random_word=$(eval "echo \${$array_name[$random_index]}")
  
  echo "$random_word"
  echo "$random_index"
}

# Funkcja do znalezienia słowa o długości co najmniej 5 znaków
find_word_with_min_length() {
  local array_name=$1
  local attempts=0
  local max_attempts=100
  
  while (( attempts < max_attempts )); do
    result=$(random_keyword "$array_name")
    word=$(echo "$result" | head -1)
    index=$(echo "$result" | tail -1)
    
    if [ ${#word} -ge 5 ]; then
      echo "$word"
      echo "$index"
      return 0
    fi
    
    attempts=$((attempts + 1))
  done
  
  echo "ERROR"
  echo "-1"
  return 1
}

# Funkcja do znalezienia haseł dodatkowych dla każdej litery hasła głównego
find_words_by_first_letters() {
  local all_words_array="$1"
  local input_word="$2"
  
  local found_words=()
  local found_indices=()
  
  # Iteracja po każdej literze wejściowego słowa
  for (( i=0; i<${#input_word}; i++ )); do
    local current_letter="${input_word:$i:1}"
    local found_match=false
    
    # Szukaj pierwszego słowa zaczynającego się na tę literę
    for (( j=0; j<$(eval "echo \${#$all_words_array[@]}"); j++ )); do
      local word=$(eval "echo \${$all_words_array[$j]}")
      
      if [[ "${word:0:1}" == "$current_letter" || "${word:0:1}" == "${current_letter^^}" || "${word:0:1}" == "${current_letter,,}" ]]; then
        found_words+=("$word")
        found_indices+=($j)
        found_match=true
        break
      fi
    done
    
    # Jeśli nie znaleziono dopasowania
    if [ "$found_match" = false ]; then
      # Specjalna obsługa dla liter l-r
      case "${current_letter,,}" in
        l) found_words+=("love"); found_indices+=(-2);;
        m) found_words+=("magic"); found_indices+=(-2);;
        n) found_words+=("night"); found_indices+=(-2);;
        o) found_words+=("ocean"); found_indices+=(-2);;
        p) found_words+=("peace"); found_indices+=(-2);;
        q) found_words+=("queen"); found_indices+=(-2);;
        r) found_words+=("river"); found_indices+=(-2);;
        *) found_words+=("BRAK"); found_indices+=(-1);;
      esac
    fi
  done
  
  echo "FOUND_WORDS_START"
  for word in "${found_words[@]}"; do
    echo "$word"
  done
  echo "FOUND_WORDS_END"
  
  echo "FOUND_INDICES_START"
  for index in "${found_indices[@]}"; do
    echo "$index"
  done
  echo "FOUND_INDICES_END"
}

draw_crossword() {
  local main_word="$1"
  local cross_words=("${!2}")
  local solved="$3"
  
  # Znajdź najdłuższe słowo pionowe dla określenia wysokości krzyżówki
  local max_length=0
  for word in "${cross_words[@]}"; do
    if [ ${#word} -gt $max_length ]; then
      max_length=${#word}
    fi
  done
  
  # Rysowanie krzyżówki
  echo "Krzyżówka:"
  echo
  
  # Rysuj górną linię z podkreśleniami dla głównego słowa
  echo -n " "
  for (( i=0; i<${#main_word}; i++ )); do
    echo -n "_ "
  done
  echo
  
  # Rysuj pierwszy wiersz (główne hasło poziomo)
  echo -n "|"
  for (( i=0; i<${#main_word}; i++ )); do
    if [[ "$solved" == "true" ]]; then
      echo -n "${main_word:$i:1}|"
    else
      echo -n "_|"
    fi
  done
  echo
  
  # Rysuj pozostałe wiersze krzyżówki
  for (( row=1; row<max_length; row++ )); do
    echo -n "|"
    for (( col=0; col<${#main_word}; col++ )); do
      local current_word="${cross_words[$col]}"
      
      # Sprawdź czy słowo jest wystarczająco długie dla tego wiersza
      if [ $row -lt ${#current_word} ]; then
        if [[ "$solved" == "true" ]]; then
          echo -n "${current_word:$row:1}|"
        else
          echo -n "_|"
        fi
      else
        echo -n " |"
      fi
    done
    echo
  done
  
  echo
  echo "Hasła:"
  echo "Poziomo: ${descriptions[$main_word_index]}"
  
  # Wyświetl opisy haseł pionowych
  for (( i=0; i<${#main_word}; i++ )); do
    local current_letter="${main_word:$i:1}"
    local current_cross_word="${cross_words[$i]}"
    local current_index="${cross_indices[$i]}"
    
    if [[ "$current_cross_word" != "BRAK" ]]; then
      if [[ $current_index -ge 0 ]]; then
        echo "Pionowo (${current_letter}): ${descriptions[$current_index]}"
      else
        echo "Pionowo (${current_letter}): [Brak opisu w słowniku]"
      fi
    fi
  done
}

# Wczytaj słownik
declare -a words
declare -a descriptions

# Sprawdź czy plik istnieje
if [ ! -f "$DICT_FILE" ]; then
  echo "Błąd: Plik słownika $DICT_FILE nie istnieje."
  exit 1
fi

# Wczytaj słowa i opisy ze słownika
while IFS=$'\t' read -r keyword description; do
  # Usuń początkową spację z opisu, jeśli występuje
  description="${description# }"
  words+=("$keyword")
  descriptions+=("$description")
done < "$DICT_FILE"

# Znajdź główne hasło
result=$(find_word_with_min_length "words")
main_word=$(echo "$result" | head -1)
main_word_index=$(echo "$result" | tail -1)

if [[ "$main_word" == "ERROR" ]]; then
  echo "Nie udało się znaleźć odpowiedniego hasła głównego."
  exit 1
fi

# Znajdź hasła dodatkowe
result=$(find_words_by_first_letters "words" "$main_word")

# Przetwarzanie wyniku
declare -a cross_words
declare -a cross_indices

capture_mode="none"
while IFS= read -r line; do
  if [[ "$line" == "FOUND_WORDS_START" ]]; then
    capture_mode="words"
  elif [[ "$line" == "FOUND_WORDS_END" ]]; then
    capture_mode="none"
  elif [[ "$line" == "FOUND_INDICES_START" ]]; then
    capture_mode="indices"
  elif [[ "$line" == "FOUND_INDICES_END" ]]; then
    capture_mode="none"
  elif [[ "$capture_mode" == "words" ]]; then
    cross_words+=("$line")
  elif [[ "$capture_mode" == "indices" ]]; then
    cross_indices+=("$line")
  fi
done <<< "$result"

# Sprawdź opcje wiersza poleceń
solved=false
print=false

for arg in "$@"; do
  if [[ "$arg" == "--solved" || "$arg" == "-s" ]]; then
    solved=true
    print=true
  elif [[ "$arg" == "--print" || "$arg" == "-p" ]]; then
    print=true
  fi
done

if [[ "$print" == "true" ]]; then
  draw_crossword "$main_word" cross_words[@] "$solved"
else
  echo "Użyj opcji --print (-p) aby wyświetlić pustą krzyżówkę lub --solved (-s) aby wyświetlić rozwiązaną krzyżówkę."
fi

exit 0
