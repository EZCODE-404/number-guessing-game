#!/bin/bash

echo "Enter your username:"
IFS= read -r username || exit 1

secret=$((RANDOM % 1000 + 1))
tries=0
