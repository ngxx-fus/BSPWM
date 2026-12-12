#!/usr/bin/env zsh

# Polybar Bluetooth indicator
# Simple icon-only mode: shows ON / OFF / Connected icon
# Click actions handled via Polybar (left: blueman-manager, right: toggle power)

# Check if Bluetooth adapter is powered on
if [ "$(bluetoothctl show 2>/dev/null | grep -i "Powered: yes")" = "" ]; then
    echo "%{F#4e5b55}󰂲 OFF%{F-}"
    exit 0
fi

# Check if any device is connected
if [ -n "$(bluetoothctl devices Connected 2>/dev/null)" ]; then
    echo "%{F#52bdff}󰂱%{F-}"
else
    echo "%{F#50a5f5}󰂯%{F-} ON"
fi
