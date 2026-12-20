#!/usr/bin/env bash
# Run from WSL. Keep Windows processes independent of the WSL filesystem.
set -euo pipefail
cd "$(dirname "$0")"
profile=$(powershell.exe -NoProfile -Command '$env:USERPROFILE' | tr -d '\r')
root="$(wslpath -u "$profile")/.glzr"
backup="$root/backups/$(date +%Y%m%d-%H%M%S)"
files=(glazewm/{config.yaml,float.ps1,workspace.ps1,startup.ps1} zebar/{settings.json,ember/{index.html,zpack.json}})
mkdir -p "$root/backups"
mkdir "$backup"
echo "Backup: $backup"
for file in "${files[@]}"; do
  if [[ -f "$root/$file" ]]; then
    mkdir -p "$backup/${file%/*}"
    cp "$root/$file" "$backup/$file"
  fi
done
for file in "${files[@]}"; do
  mkdir -p "$root/${file%/*}"
  cp "$file" "$root/$file"
done
