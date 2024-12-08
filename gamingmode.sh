#!/bin/bash

if [[ "$1" == "off" ]]; then
    emacs --daemon &
    conky -c /home/sougato/.config/conky/config.conf &
    picom &
else
    killall emacs
    killall conky
    killall picom
fi
