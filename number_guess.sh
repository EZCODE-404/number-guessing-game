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
