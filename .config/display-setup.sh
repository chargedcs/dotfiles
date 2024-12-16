#!/bin/bash
xrandr --output eDP-1-1 --off --output HDMI-1-1 --primary --mode 1920x1080 --rate 119.98

xrandr --newmode "1440x1080_119.98"  276.00  1440 1560 1712 1984  1080 1083 1087 1160 -hsync -vsync
xrandr --addmode HDMI-1-1 "1440x1080_119.98"
xrandr --newmode "1440x1080_144.00"  338.50  1440 1568 1720 2000  1080 1083 1087 1177 -hsync -vsync
xrandr --addmode HDMI-1-1 "1440x1080_144.00"
