# shellcheck shell=bash
set -euo pipefail
umask 077

# Escape in slurp cancels without opening Satty.
geometry="$(slurp)" || exit 0
[[ -n "$geometry" ]] || exit 0

pictures_dir="$(xdg-user-dir PICTURES)"
if [[ -z "$pictures_dir" ]]; then
  pictures_dir="$HOME/Pictures"
fi
output_dir="$pictures_dir/Screenshots"
mkdir -p -- "$output_dir"

capture_dir="$(mktemp -d)"
trap 'rm -rf -- "$capture_dir"' EXIT
grim -g "$geometry" "$capture_dir/capture.png"

output="$output_dir/annotated-$(date +%Y-%m-%d_%H-%M-%S-%N).png"
satty --filename "$capture_dir/capture.png" \
  --output-filename "$output" \
  --copy-command 'wl-copy --type image/png'
