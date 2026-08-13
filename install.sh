#!/usr/bin/env bash
# Install a daily cron job that deletes Elgato Stream Deck logs.
set -euo pipefail

if [ "$(uname -s)" != "Darwin" ]; then
  echo "This tool is for macOS. Elgato Stream Deck logs live in ~/Library." >&2
  exit 1
fi

ROOT="$(cd "$(dirname "$0")" && pwd)"
SRC="$ROOT/bin/cleanup-elgato-logs.sh"
BIN_DIR="${ELGATO_LOG_CLEANER_BIN:-$HOME/.local/bin}"
DEST="$BIN_DIR/cleanup-elgato-logs.sh"
CRON_SCHEDULE="${ELGATO_LOG_CLEANER_SCHEDULE:-0 3 * * *}"
CRON_LINE="$CRON_SCHEDULE $DEST"

mkdir -p "$BIN_DIR"
cp "$SRC" "$DEST"
chmod +x "$DEST"

existing="$(crontab -l 2>/dev/null || true)"
if printf '%s\n' "$existing" | grep -Fq "$DEST"; then
  echo "Cron job already installed."
else
  {
    printf '%s\n' "$existing"
    printf '%s\n' "$CRON_LINE"
  } | grep -v '^$' | crontab -
  echo "Installed daily cron job: $CRON_LINE"
fi

echo "Script: $DEST"
echo
echo "If the job never runs, grant Full Disk Access to /usr/sbin/cron"
echo "in System Settings → Privacy & Security → Full Disk Access."
echo
echo "Run now with: $DEST"
echo "Uninstall with: $ROOT/uninstall.sh"
