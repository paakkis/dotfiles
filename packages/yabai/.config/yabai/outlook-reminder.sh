#!/usr/bin/env bash
# Move an Outlook reminder window to the top-right corner of the focused display.
WID="${YABAI_WINDOW_ID:-$1}"
[ -z "$WID" ] && exit 0
PAD=15
BAR=30
read -r DX DY DW <<< "$(yabai -m query --displays --display | /opt/homebrew/bin/jq -r '.frame | "\(.x) \(.y) \(.w)"')"
WW=$(yabai -m query --windows --window "$WID" | /opt/homebrew/bin/jq -r '.frame.w')
X=$(echo "$DX + $DW - $WW - $PAD" | bc)
Y=$(echo "$DY + $BAR + $PAD" | bc)
yabai -m window "$WID" --move abs:"${X%.*}":"${Y%.*}"
