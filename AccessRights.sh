#!/bin/bash

# checking if all arguments are provided
if [ $# -eq 0 ]; then
    echo "Error: No arguments provided."
    exit 1
fi

#checking if the file exists
if  [ ! -e "$1" ]; then
    echo "Error: File $1 does not exist."
    exit 1
fi

# Print access rights for the file
FILE="$1"
echo "Access rights for $FILE:"

LS_OUTPUT=$(ls -l "$FILE")

RIGHTS=$(echo "$LS_OUTPUT" | awk '{print $1}')
OWNER=$(echo "$LS_OUTPUT" | awk '{print $3}')
GROUP=$(echo "$LS_OUTPUT" | awk '{print $4}')

echo "Access rights: $RIGHTS"
echo "Owner: $OWNER"
echo "Group: $GROUP"
echo

echo "Description of a file:"
file "$FILE"

# Checking is owner is logged in
is_logged_in() {
    local owner="$1"
    if who | grep -q "^$owner "; then
        echo -e "File owner ($owner) is curerently logged in"

        echo "User info:"
        id "$owner"
    fi
}


# echo "$OWNER"
is_logged_in "$OWNER"


# ID $OWNER
