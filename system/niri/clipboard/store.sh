# shellcheck shell=bash
set -euo pipefail
umask 077

state_dir="${XDG_RUNTIME_DIR:?XDG_RUNTIME_DIR is not set}/niri-clipboard"
mkdir -p -- "$state_dir"
exec 9>"$state_dir/lock"
flock 9

# A copy already in flight must not enter history after pausing.
if [[ -e "$state_dir/paused" ]]; then
  exit 0
fi

cliphist store
