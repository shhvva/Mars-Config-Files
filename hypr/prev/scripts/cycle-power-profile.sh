#!/bin/bash
# cycle-power-profile.sh

current=$(powerprofilesctl get)

if [[ "$current" == "performance" ]]; then
    next="power-saver"
elif [[ "$current" == "power-saver" ]]; then
    next="balanced"
else
    next="performance"
fi

powerprofilesctl set "$next"

# Set notification text and icon based on the new profile
case "$next" in
    "performance")
        text="BLACK HOLE ACTIVATED"
        icon_path="$HOME/Pictures/icons/performance.png"
        ;;
    "power-saver")
        text="ECO MODE"
        icon_path="$HOME/Pictures/icons/power-saver.png"
        ;;
    "balanced")
        text="BALANCED"
        icon_path="$HOME/Pictures/icons/balanced.png"
        ;;
esac

notify-send "$text" -i "$icon_path"
