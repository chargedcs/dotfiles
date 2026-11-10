#!/usr/bin/env bash
selection=$(printf '%s\n' Selection Everything | rofi -dmenu -mesg Screenshot -theme config.rasi) || exit 0
case "$selection" in
    Selection) gscreenshot -s ;;
    Everything) gscreenshot ;;
esac
