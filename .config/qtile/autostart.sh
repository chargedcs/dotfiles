#!/bin/sh

#xrandr --output eDP-1-1 --off
#xrandr --output HDMI-1-1 --mode 1920x1080  --rate 119.98

flameshot &
conky -c .config/conky/config.conf &
#polychromatic-tray-applet &
blueman-applet &
picom &
volumeicon &
klipper &
nm-applet &
nitrogen --restore &
mpv --no-video ~/Music/startup.mp3 &
/usr/bin/emacs --daemon &
lxsession &
