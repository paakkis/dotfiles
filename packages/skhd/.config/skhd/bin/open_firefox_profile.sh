#!/usr/bin/env bash
set -euo pipefail

# Requires: yabai, jq
# Usage: open_firefox_profile.sh "Profile 1"

PROFILE="${1:-Default}"

# capture existing Firefox window ids before launching
before_ids=($(yabai -m query --windows \
  | jq -r '.[] | select(.app=="Firefox") | .id'))

# capture currently focused Firefox window (if any) to swap with
focused_ff_id="$(yabai -m query --windows \
  | jq -r '.[] | select(.app=="Firefox" and .focused==1) | .id' || true)"

# Launch Firefox with the requested profile as a new instance
#   - On macOS, use `open -na` and pass profile args to the app.
#   - `--no-remote` ensures separate instances per profile.
open -na "Firefox" --args -P "${PROFILE}" --no-remote --new-instance >/dev/null 2>&1 || true

# Wait for the new Firefox window to appear (up to ~5s)
new_id=""
for _ in {1..50}; do
  sleep 0.1
  now_ids=($(yabai -m query --windows \
    | jq -r '.[] | select(.app=="Firefox") | .id'))
  # find an id in now_ids that was not in before_ids
  for id in "${now_ids[@]:-}"; do
    if [[ ! " ${before_ids[*]-} " =~ " ${id} " ]]; then
      new_id="$id"
      break
    fi
  done
  [[ -n "$new_id" ]] && break
done

# If we failed to detect a new window, just stop here
[[ -z "$new_id" ]] && exit 0

# Focus the new window (so swap is deterministic)
yabai -m window --focus "$new_id" >/dev/null 2>&1 || true

# If there was a focused Firefox window before, swap places
if [[ -n "${focused_ff_id:-}" ]]; then
  # swap the newly created window with the previously focused Firefox window
  yabai -m window --swap "$focused_ff_id" >/dev/null 2>&1 || true
  # keep focus on the newly opened window
  yabai -m window --focus "$new_id" >/dev/null 2>&1 || true
fi
