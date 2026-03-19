#!/bin/bash

echo "Logged in users:"
who
echo

# echo "$(whoami)'s session details:"
# echo "Username: $(whoami)"
# echo "User ID: $(id -u)"
# echo "Group ID: $(id -g)"
# echo "Home directory: $(echo $HOME)"
# echo "Shell: $(echo $SHELL)"
# echo


echo "$(whoami)'s sessions:"
who | grep "$(whoami)"