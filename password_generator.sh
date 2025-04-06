#!/bin/bash

# Function to generate a random password
generateRandomPassword() {
    local length=$1        # Length of the password
    local charset=$2       # Set of characters to use
    < /dev/urandom tr -dc "$charset" | head -c "$length"
}

# Check the first argument to determine the difficulty level
if [ "$1" = "easy" ]; then
    # Generate an 8-character password with only alphabetic characters
    password=$(generateRandomPassword 8 "a-zA-Z")
elif [ "$1" = "medium" ]; then
    # Generate a 12-character password with alphabetic characters and some symbols
    password=$(generateRandomPassword 12 "a-zA-Z.!#")
elif [ "$1" = "hard" ]; then
    # Generate a 20-character password with alphabetic characters and a wider range of symbols
    password=$(generateRandomPassword 20 "a-zA-Z.!#@,?^$")
else
    # Invalid input message
    echo "Invalid Input. Please Provide Again a Valid Input (\"easy\", \"medium\", \"hard\")"
    exit 1
fi

# Print the new password
echo "New Password is: $password"
