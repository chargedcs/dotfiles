#!/bin/sh

picom &
volumeicon &
klipper &
nm-applet &
nitrogen --restore &
mpv --no-video ~/Music/startup.mp3 &
/usr/bin/emacs --daemon &
lxsession &
