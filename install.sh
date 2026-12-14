#!/usr/bin/env bash
set -euo pipefail

DOTS_DIR="$(cd -- "$(dirname -- "$(readlink -f -- "$0")")" && pwd)"
BACKUP_ROOT="$DOTS_DIR/.backups"

files() {
  cat <<'MAP'
hypr/hyprland.lua|.config/hypr/hyprland.lua
quickshell/main/shell.qml|.config/quickshell/main/shell.qml
quickshell/rofi-wallpaper|.config/quickshell/rofi-wallpaper
rofi/cliphist|.config/rofi/cliphist
kitty/kitty.conf|.config/kitty/kitty.conf
fish/config.fish|.config/fish/config.fish
fastfetch/config.jsonc|.config/fastfetch/config.jsonc
fastfetch/raven.txt|.config/fastfetch/raven.txt
polybar/scripts/arch_updates.sh|.config/polybar/scripts/arch_updates.sh
polybar/scripts/info-hackspeed.sh|.config/polybar/scripts/info-hackspeed.sh
polybar/scripts/weather-openmap.sh|.config/polybar/scripts/weather-openmap.sh
MAP
}

split_entry() {
  IFS='|' read -r source_rel destination_rel
}

is_managed_link() {
  [[ -L "$1" ]] &&
    [[ "$(readlink -f -- "$1" 2>/dev/null || true)" == "$(readlink -f -- "$2")" ]]
}

do_install() {
  local entry source_rel destination_rel source destination backup_dir="" backup_path
  while IFS='|' read -r source_rel destination_rel; do
    source="$DOTS_DIR/$source_rel"
    destination="$HOME/$destination_rel"
    [[ -f "$source" ]] || { echo "Missing dotfile: $source" >&2; return 1; }
    mkdir -p -- "$(dirname -- "$destination")"
    if is_managed_link "$destination" "$source"; then
      echo "Already linked: $destination"
      continue
    fi
    if [[ -e "$destination" || -L "$destination" ]]; then
      if [[ -z "$backup_dir" ]]; then
        backup_dir="$BACKUP_ROOT/$(date +%Y%m%d-%H%M%S)"
        mkdir -p -- "$backup_dir"
      fi
      backup_path="$backup_dir/$destination_rel"
      mkdir -p -- "$(dirname -- "$backup_path")"
      mv -- "$destination" "$backup_path"
      echo "Backed up: $destination -> $backup_path"
    fi
    ln -s -- "$source" "$destination"
    echo "Linked: $destination"
  done < <(files)
  if [[ -n "$backup_dir" ]]; then
    echo "Original configs backed up under: $backup_dir"
  fi
}

do_status() {
  local source_rel destination_rel source destination failed=0
  while IFS='|' read -r source_rel destination_rel; do
    source="$DOTS_DIR/$source_rel"
    destination="$HOME/$destination_rel"
    if is_managed_link "$destination" "$source"; then
      echo "linked  $destination"
    elif [[ -e "$destination" || -L "$destination" ]]; then
      echo "other   $destination"
      failed=1
    else
      echo "missing $destination"
      failed=1
    fi
  done < <(files)
  return "$failed"
}

do_restore() {
  local latest="" restore_dir="" rescue_dir="" source_rel destination_rel source destination saved
  if [[ -d "$BACKUP_ROOT" ]]; then
    latest="$(find "$BACKUP_ROOT" -mindepth 1 -maxdepth 1 -type d ! -name 'restore-rescue-*' -printf '%f\n' | sort | tail -n 1)"
    [[ -z "$latest" ]] || restore_dir="$BACKUP_ROOT/$latest"
  fi
  while IFS='|' read -r source_rel destination_rel; do
    source="$DOTS_DIR/$source_rel"
    destination="$HOME/$destination_rel"
    saved=""
    if [[ -n "$restore_dir" ]]; then
      saved="$restore_dir/$destination_rel"
    fi
    if is_managed_link "$destination" "$source"; then
      rm -- "$destination"
    elif [[ -e "$destination" || -L "$destination" ]]; then
      if [[ -z "$rescue_dir" ]]; then
        rescue_dir="$BACKUP_ROOT/restore-rescue-$(date +%Y%m%d-%H%M%S)"
      fi
      mkdir -p -- "$rescue_dir/$(dirname -- "$destination_rel")"
      mv -- "$destination" "$rescue_dir/$destination_rel"
    fi
    if [[ -n "$saved" && ( -e "$saved" || -L "$saved" ) ]]; then
      mkdir -p -- "$(dirname -- "$destination")"
      mv -- "$saved" "$destination"
      echo "Restored: $destination"
    else
      echo "Unlinked managed dotfile: $destination"
    fi
  done < <(files)
  [[ -z "$rescue_dir" ]] || echo "Preserved changed files under: $rescue_dir"
}

command_name=install
if [[ $# -gt 0 ]]; then
  command_name="$1"
fi
case "$command_name" in
  install) do_install ;;
  status) do_status ;;
  restore) do_restore ;;
  -h|--help|help) echo "Usage: $0 [install|status|restore]" ;;
  *) echo "Unknown command: $command_name" >&2; echo "Usage: $0 [install|status|restore]" >&2; exit 2 ;;
esac
