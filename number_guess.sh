#!/bin/bash
# This script plays the number guessing game with a PostgreSQL database
# This script plays the number guessing game with a PostgreSQL database
set -e

PSQL="psql --username=freecodecamp --dbname=number_guess -t --no-align -q -c"

echo "Enter your username:"
read USERNAME

USERNAME_ESCAPED=${USERNAME//\'/\'\'}

$PSQL "CREATE TABLE IF NOT EXISTS users (username VARCHAR(22) PRIMARY KEY, games_played INTEGER DEFAULT 0 NOT NULL, best_game INTEGER DEFAULT 0 NOT NULL);"

USER_DATA=$($PSQL "SELECT games_played,best_game FROM users WHERE username='$USERNAME_ESCAPED';")

if [[ -z $USER_DATA ]]; then
  echo "Welcome, $USERNAME! It looks like this is your first time here."
else
  IFS="|" read GAMES_PLAYED BEST_GAME <<< "$USER_DATA"
  echo "Welcome back, $USERNAME! You have played $GAMES_PLAYED games, and your best game took $BEST_GAME guesses."
fi

SECRET_NUMBER=$(( RANDOM % 1000 + 1 ))
NUMBER_OF_GUESSES=0

echo "Guess the secret number between 1 and 1000:"

while true; do
  read GUESS

  if [[ ! $GUESS =~ ^[+-]?[0-9]+$ ]]; then
    echo "That is not an integer, guess again:"
    continue
  fi

  ((NUMBER_OF_GUESSES += 1))

  if (( GUESS < SECRET_NUMBER )); then
    echo "It's higher than that, guess again:"
  elif (( GUESS > SECRET_NUMBER )); then
    echo "It's lower than that, guess again:"
  else
    echo "You guessed it in $NUMBER_OF_GUESSES tries. The secret number was $SECRET_NUMBER. Nice job!"
    break
  fi

done

if [[ -z $USER_DATA ]]; then
  $PSQL "INSERT INTO users(username,games_played,best_game) VALUES('$USERNAME_ESCAPED',1,$NUMBER_OF_GUESSES);"
else
  if (( NUMBER_OF_GUESSES < BEST_GAME )); then
    $PSQL "UPDATE users SET games_played = games_played + 1, best_game = $NUMBER_OF_GUESSES WHERE username = '$USERNAME_ESCAPED';"
  else
    $PSQL "UPDATE users SET games_played = games_played + 1 WHERE username = '$USERNAME_ESCAPED';"
  fi
fi
