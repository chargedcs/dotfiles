#!/usr/bin/env bash
word=${1:-}
if [[ -z "$word" ]]; then
    word=$(rofi -dmenu -p 'Traduction WordReference') || exit 0
fi
if [[ -n "$word" ]]; then
    firefox "https://www.wordreference.com/enfr/$word"
fi
