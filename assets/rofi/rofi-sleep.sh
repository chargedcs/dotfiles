#!/usr/bin/env bash
selection=$(printf '%s\n' 'Shut Down' Restart Sleep 'Log Out' | rofi -dmenu -mesg 'Power Menu' -theme config.rasi) || exit 0
case "$selection" in
    'Shut Down') systemctl poweroff ;;
    Restart) systemctl reboot ;;
    Sleep)
        # hyprlock's ready signal is not exposed here; retain the existing delay.
        hyprlock &
        sleep 0.2
        systemctl suspend
        ;;
    'Log Out')
        case "${XDG_CURRENT_DESKTOP,,}" in
            *niri*) niri msg action quit ;;
            *hyprland*) hyprctl dispatch exit ;;
            *sway*) swaymsg exit ;;
            *) printf '%s\n' 'Unknown desktop; log out from its own menu.' >&2; exit 1 ;;
        esac
        ;;
esac
