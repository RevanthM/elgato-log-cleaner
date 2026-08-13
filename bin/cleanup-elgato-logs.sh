#!/usr/bin/env bash
# Delete Elgato Stream Deck log files so they cannot fill the disk.
set -euo pipefail

LOGDIR="${ELGATO_LOG_DIR:-$HOME/Library/Logs/ElgatoStreamDeck}"
DRY_RUN=0

usage() {
  cat <<'EOF'
Usage: cleanup-elgato-logs.sh [--dry-run] [--help]

Deletes *.log files in ~/Library/Logs/ElgatoStreamDeck.

Elgato Stream Deck's Camera Hub plugin can write unbounded logs.
On one Mac this grew to 105 GB and filled a 228 GB SSD.

Options:
  --dry-run   Print files that would be deleted, then exit
  --help      Show this help

Environment:
  ELGATO_LOG_DIR   Override the log directory
EOF
}

for arg in "$@"; do
  case "$arg" in
    --dry-run) DRY_RUN=1 ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      echo "Unknown option: $arg" >&2
      usage >&2
      exit 2
      ;;
  esac
done

if [ ! -d "$LOGDIR" ]; then
  exit 0
fi

deleted=0
bytes=0

while IFS= read -r -d '' file; do
  size=$(stat -f '%z' "$file" 2>/dev/null || stat -c '%s' "$file")
  if [ "$DRY_RUN" -eq 1 ]; then
    printf '%s\t%s\n' "$size" "$file"
  else
    rm -f "$file"
  fi
  deleted=$((deleted + 1))
  bytes=$((bytes + size))
done < <(find "$LOGDIR" -maxdepth 1 -type f -name '*.log' -print0)

if [ -t 1 ] && [ "$deleted" -gt 0 ]; then
  if [ "$DRY_RUN" -eq 1 ]; then
    printf 'Would delete %s file(s), %s bytes\n' "$deleted" "$bytes"
  else
    printf 'Deleted %s file(s), freed %s bytes\n' "$deleted" "$bytes"
  fi
fi
