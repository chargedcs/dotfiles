#!/usr/bin/env bash

# Current Theme
theme='config'

window="Window"
selection="Selection"
everything="Everything"

# Rofi CMD
rofi_cmd() {
	rofi -dmenu \
		-mesg "Screenshot" \
		-theme ${theme}.rasi
}

# Pass variables to rofi dmenu
run_rofi() {
	echo -e "$selection\n$everything" | rofi_cmd
}

menu_option="$(run_rofi)"
if [[ ! -z "$menu_option" ]]
then
	case $menu_option in 
		$window)
		gscreenshot
			;;
		$selection)
		gscreenshot -s
			;;
		$everything)
		gscreenshot
			;;
	esac
fi
