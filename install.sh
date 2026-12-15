#!/usr/bin/env bash
# Azahar RF with the Mods menu, kept up to date, for ArmadaOS.
#   bash install.sh            install it and turn automatic updates on
#   azahar-rf-update           look for an update now
#   azahar-rf-update rollback  go back to the version before, and turn updates off
#   azahar-rf-update on | off  turn automatic updates on or off
set -euo pipefail
URL="${AZAHAR_RF_URL:-https://github.com/christianball123/azahar-rf-thor/releases/latest/download}"
APPS="$HOME/Applications"
APP="$APPS/Azahar-RF.AppImage"
PREVIOUS="$APPS/Azahar-RF.previous"
TOOL="$HOME/.local/bin/azahar-rf-update"
UNITS="$HOME/.config/systemd/user"

say() { echo "Azahar RF: $*"; }
tell() { say "$*"; command -v notify-send > /dev/null && notify-send "Azahar RF" "$*" 2> /dev/null || true; }
sum() { sha256sum "$1" | cut -d' ' -f1; }

update() {
  local want part
  mkdir -p "$APPS"
  exec 9> "$APPS/.azahar-rf-update.lock"
  flock -n 9 || { say "an update is already running"; return 0; }
  want=$(curl -fsSL --retry 3 --connect-timeout 15 "$URL/Azahar-RF.AppImage.sha256" | cut -d' ' -f1) ||
    { say "could not reach the download page (no internet, or the GitHub repo is private)"; return 1; }
  [[ "$want" =~ ^[0-9a-f]{64}$ ]] || { say "unexpected answer from the download page"; return 1; }
  if [ -f "$APP" ] && [ "$(sum "$APP")" = "$want" ]; then say "already the newest version"; return 0; fi
  say "downloading the new version..."
  part="$APPS/.Azahar-RF.part"
  curl -fL --retry 3 --connect-timeout 15 -sS -o "$part" "$URL/Azahar-RF.AppImage" ||
    { say "the download failed; nothing was changed"; return 1; }
  if [ "$(sum "$part")" != "$want" ]; then say "the download was damaged; nothing was changed"; return 1; fi
  chmod +x "$part"
  # A running game keeps the old file open, so it can be replaced at any time
  if [ -f "$APP" ]; then cp -f --reflink=auto "$APP" "$PREVIOUS"; chmod -x "$PREVIOUS"; fi
  mv -f "$part" "$APP"
  tell "Updated. It is used the next time you open it."
}

turn_on() {
  mkdir -p "$UNITS"
  cat > "$UNITS/azahar-rf-update.service" <<U
[Unit]
Description=Update Azahar RF
[Service]
Type=oneshot
ExecStart=/bin/bash "$TOOL" update
U
  cat > "$UNITS/azahar-rf-update.timer" <<U
[Unit]
Description=Look for Azahar RF updates
[Timer]
OnStartupSec=2min
OnCalendar=00/6:00
RandomizedDelaySec=5min
Persistent=true
[Install]
WantedBy=timers.target
U
  systemctl --user daemon-reload
  systemctl --user enable --now azahar-rf-update.timer
  say "automatic updates are on"
}
turn_off() { systemctl --user disable --now azahar-rf-update.timer || true; say "automatic updates are off"; }

main() {
  case "${1:-}" in
    update) update ;;
    on) turn_on ;;
    off) turn_off ;;
    rollback)
      [ -f "$PREVIOUS" ] || { say "there is no earlier version to go back to"; exit 1; }
      turn_off; cp -f --reflink=auto "$PREVIOUS" "$APP.tmp"; chmod +x "$APP.tmp"; mv -f "$APP.tmp" "$APP"
      say "went back to the version before" ;;
    "")
      update
      if [ "$(realpath "$0")" != "$(realpath -m "$TOOL")" ]; then
        mkdir -p "$(dirname "$TOOL")"; install -m755 "$0" "$TOOL"; turn_on
      fi ;;
    *) sed -n '2,7p' "$0"; exit 1 ;;
  esac
}
main "$@"; exit
