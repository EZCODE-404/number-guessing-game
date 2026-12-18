#!/bin/bash

echo "Enter your username:"
IFS= read -r username || exit 1

secret=$((RANDOM % 1000 + 1))
tries=0

stats=$(psql -XAt -U freecodecamp -d number_guess -v name="$username" -v ON_ERROR_STOP=1 <<'SQL'
SELECT COUNT(*), MIN(guesses) FROM games WHERE username = :'name';
SQL
) || exit 1

IFS='|' read -r games best <<< "$stats"
if (( games == 0 )); then
  echo "Welcome, $username! It looks like this is your first time here."
else
  echo "Welcome back, $username! You have played $games games, and your best game took $best guesses."
fi

echo "Guess the secret number between 1 and 1000:"
while read -r guess; do
  if [[ ! $guess =~ ^[0-9]+$ ]]; then
    echo "That is not an integer, guess again:"
    continue
  fi

  ((tries++))
  if (( 10#$guess < secret )); then
    echo "It's higher than that, guess again:"
  elif (( 10#$guess > secret )); then
    echo "It's lower than that, guess again:"
  else
    echo "You guessed it in $tries tries. The secret number was $secret. Nice job!"
    psql -Xq -U freecodecamp -d number_guess -v name="$username" -v tries="$tries" -v ON_ERROR_STOP=1 <<'SQL' || exit 1
INSERT INTO games (username, guesses) VALUES (:'name', :tries);
SQL
    break
  fi
done
