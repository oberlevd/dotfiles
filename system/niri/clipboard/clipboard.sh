# shellcheck shell=bash

selection="$(cliphist list | fuzzel --dmenu --prompt='Буфер: ')" \
  || exit 0

if [[ -n "$selection" ]]; then
  printf '%s\n' "$selection" | cliphist decode | wl-copy
fi
