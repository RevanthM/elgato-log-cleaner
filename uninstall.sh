#!/usr/bin/env bash
# Remove the Elgato log cleaner cron job and installed script.
set -euo pipefail

BIN_DIR="${ELGATO_LOG_CLEANER_BIN:-$HOME/.local/bin}"
DEST="$BIN_DIR/cleanup-elgato-logs.sh"

existing="$(crontab -l 2>/dev/null || true)"
if printf '%s\n' "$existing" | grep -Fq "$DEST"; then
  printf '%s\n' "$existing" | grep -Fv "$DEST" | crontab -
  echo "Removed cron job."
else
  echo "No cron job found."
fi

if [ -f "$DEST" ]; then
  rm -f "$DEST"
  echo "Removed $DEST"
fi
