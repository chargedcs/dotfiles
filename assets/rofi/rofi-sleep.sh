#!/usr/bin/env bash

# Current Theme
theme='config'

poweroff="Shut Down"
reboot="Restart"
suspend="Sleep"
logout="Log Out"

# Rofi CMD
rofi_cmd() {
    rofi -dmenu \
    -mesg "Power Menu" \
    -theme ${theme}.rasi
}

# Pass variables to rofi dmenu
run_rofi() {
    echo -e "$poweroff\n$reboot\n$suspend\n$logout" | rofi_cmd
}

menu_option="$(run_rofi)"
if [[ ! -z "$menu_option" ]]
then
    case $menu_option in 
        $poweroff)
            poweroff
            ;;
        $reboot)
            reboot
            ;;
        $suspend)
            hyprlock &
            sleep 0.2
            systemctl suspend
            ;;
        $logout)
            # can't be asked to do something proper, so I just run every command until it works hahahaha
            niri msg action quit; hyprctl dispatch exit; swaymsg exit
            ;;
    esac
fi
