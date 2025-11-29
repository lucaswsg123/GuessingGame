#!/bin/bash

PSQL="psql --username=freecodecamp --dbname=number_guess -t --no-align -c"

# Get username
echo Enter your username:
read USERNAME

# Query database for user data
USER_DATA=$($PSQL "SELECT username, COUNT(username) AS games_played, MIN(guesses) AS best_game FROM games WHERE UPPER(username)=UPPER('$USERNAME') GROUP BY username;")
if [[ -z $USER_DATA ]]
then
  # New user
  echo "Welcome, $USERNAME! It looks like this is your first time here."
else
  # Get user data
  echo $USER_DATA | while IFS="|" read NAME GAMES_PLAYED BEST_GAME
  do
  # Welcome existing user  
  echo "Welcome back, $NAME! You have played $GAMES_PLAYED games, and your best game took $BEST_GAME guesses."
  done

fi


# Generate a random number
RANDOM_NUMBER=$(($RANDOM % 1000 + 1))
echo "Guess the secret number between 1 and 1000:"

# Guess
read GUESS


# Check guess
re='^[0-9]+$'
GUESS_COUNT=1
while [[ $GUESS -ne $RANDOM_NUMBER ]]
do
  if ! [[ $GUESS =~ $re ]]
  then
    # Handle non-integers
    echo "That is not an integer, guess again:"
  elif [[ $GUESS < $RANDOM_NUMBER ]]
  then
    echo "It's higher than that, guess again:"
  elif [[ $GUESS > $RANDOM_NUMBER ]]
  then
    echo "It's lower than that, guess again:"
  fi

  read GUESS
  GUESS_COUNT=$(($GUESS_COUNT+1))
done

echo "You guessed it in $GUESS_COUNT tries. The secret number was $RANDOM_NUMBER. Nice job!"

# Add game data to database
SAVE_DATA=$($PSQL "INSERT INTO games(username, guesses) VALUES('$USERNAME', $GUESS_COUNT);")
