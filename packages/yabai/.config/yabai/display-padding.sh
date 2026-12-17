#!/usr/bin/env sh
# Set top_padding per space based on the width of the display it is on:
# big external screen -> 30, laptop screen -> 15.

export PATH="/opt/homebrew/bin:$PATH"

yabai -m query --spaces | jq -r '.[] | "\(.index) \(.display)"' | while read -r space display; do
  width=$(yabai -m query --displays --display "$display" | jq '.frame.w | floor')
  if [ "$width" -gt 2000 ]; then
    padding=30
  else
    padding=15
  fi
  yabai -m config --space "$space" top_padding "$padding"
done
