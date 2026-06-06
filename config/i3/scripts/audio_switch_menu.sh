#!/bin/bash

# Get a list of available audio devices
audio_devices=$(pactl list sinks | awk '/Name: /{print $2}' | cut -c 2- | rev | cut -c 2- | rev)

# Use Rofi to display the menu and select an audio device
selected_device=$(echo "$audio_devices" | rofi -dmenu -p "Select Audio Device:")

# Switch audio output to the selected device
pactl set-default-sink "$selected_device"

