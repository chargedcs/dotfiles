#!/bin/sh

# simple script to translate EN to FR
if [ -z "$1" ]; then
    word=$(rofi -dmenu -p "Traduction WordReference")
else
    word="$1"
fi

[ -n "$word" ] && firefox "https://www.wordreference.com/enfr/$word"
