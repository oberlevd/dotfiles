# shellcheck shell=bash
set -euo pipefail
umask 077

state_dir="${XDG_RUNTIME_DIR:?XDG_RUNTIME_DIR is not set}/niri-clipboard"
mkdir -p -- "$state_dir"

watchers=(
  niri-clipboard-text.service
  niri-clipboard-image.service
)

pick_entry() {
  local entries
  entries="$(cliphist list)"
  if [[ -z "$entries" ]]; then
    notify-send "Буфер обмена" "История пуста"
    return 1
  fi
  printf '%s\n' "$entries" | fuzzel --dmenu --prompt="$1"
}

toggle_history() {
  exec 9>"$state_dir/lock"
  flock 9
  if [[ -e "$state_dir/paused" ]]; then
    rm -f -- "$state_dir/paused"
    flock -u 9
    systemctl --user start "${watchers[@]}"
    notify-send "Буфер обмена" "Запись истории возобновлена"
  else
    : > "$state_dir/paused"
    flock -u 9
    systemctl --user stop "${watchers[@]}"
    notify-send "Буфер обмена" "Запись истории приостановлена"
  fi
}

action="${1:-pick}"
if [[ "$action" == "menu" ]]; then
  pause_label="Приостановить историю"
  if [[ -e "$state_dir/paused" ]]; then
    pause_label="Возобновить историю"
  fi
  choice="$(printf '%s\n' \
    "Выбрать запись" "Удалить запись" "Очистить историю" "$pause_label" \
    | fuzzel --dmenu --prompt='Буфер: ')" || exit 0
  case "$choice" in
    "Выбрать запись") action="pick" ;;
    "Удалить запись") action="delete" ;;
    "Очистить историю") action="clear" ;;
    "$pause_label") action="toggle" ;;
    *) exit 0 ;;
  esac
fi

case "$action" in
  pick)
    selection="$(pick_entry 'Вставить в буфер: ')" || exit 0
    [[ -n "$selection" ]] || exit 0
    printf '%s\n' "$selection" | cliphist decode | wl-copy
    ;;
  delete)
    selection="$(pick_entry 'Удалить запись: ')" || exit 0
    [[ -n "$selection" ]] || exit 0
    exec 9>"$state_dir/lock"
    flock 9
    printf '%s\n' "$selection" | cliphist delete
    flock -u 9
    notify-send "Буфер обмена" "Запись удалена"
    ;;
  clear)
    answer="$(printf '%s\n' "Отмена" "Очистить историю" \
      | fuzzel --dmenu --prompt='Удалить всю историю? ')" || exit 0
    [[ "$answer" == "Очистить историю" ]] || exit 0
    exec 9>"$state_dir/lock"
    flock 9
    cliphist wipe
    flock -u 9
    notify-send "Буфер обмена" "История очищена"
    ;;
  toggle)
    toggle_history
    ;;
  *)
    printf 'Usage: niri-clipboard [pick|menu|delete|clear|toggle]\n' >&2
    exit 2
    ;;
esac
