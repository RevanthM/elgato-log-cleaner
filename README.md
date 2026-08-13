# elgato-log-cleaner

Daily cleanup for runaway [Elgato Stream Deck](https://www.elgato.com/stream-deck) Camera Hub logs on macOS.

Stream Deck's Camera Hub plugin can write unbounded `*.log` files under `~/Library/Logs/ElgatoStreamDeck`. On one Mac that produced a **105 GB** `com.elgato.camerahub3.log` and filled a 228 GB SSD down to 3.5 GB free. Deleting the logs freed about 107 GB immediately.

This repo installs a daily cron job that deletes those logs before they fill the disk again.

## Install

```bash
git clone https://github.com/RevanthM/elgato-log-cleaner.git
cd elgato-log-cleaner
./install.sh
```

That copies the script to `~/.local/bin/cleanup-elgato-logs.sh` and schedules it for **3:00 AM** every day.

Run it once immediately:

```bash
~/.local/bin/cleanup-elgato-logs.sh
```

Preview without deleting:

```bash
~/.local/bin/cleanup-elgato-logs.sh --dry-run
```

## What it deletes

Only `*.log` files in:

```text
~/Library/Logs/ElgatoStreamDeck
```

JSON files in that folder are left alone. Nothing else on the disk is touched.

## Uninstall

```bash
./uninstall.sh
```

## macOS cron note

If the job never runs, grant Full Disk Access to `/usr/sbin/cron` in **System Settings → Privacy & Security → Full Disk Access**.

## Customize

| Variable | Default | Purpose |
| --- | --- | --- |
| `ELGATO_LOG_DIR` | `~/Library/Logs/ElgatoStreamDeck` | Log directory to clean |
| `ELGATO_LOG_CLEANER_BIN` | `~/.local/bin` | Where `install.sh` copies the script |
| `ELGATO_LOG_CLEANER_SCHEDULE` | `0 3 * * *` | Cron schedule |

Example: run at 4:30 AM instead.

```bash
ELGATO_LOG_CLEANER_SCHEDULE='30 4 * * *' ./install.sh
```

## License

[MIT](LICENSE)
