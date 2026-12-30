#!/bin/bash
# Unraid "User Scripts" plugin: add a new script, paste this in, and schedule it
# (for example "Scheduled Daily"). Put anilist-sonarr.py and your
# anilist-sonarr.conf on the flash drive or in appdata first.
# Unraid's python3 has no working ssl module; the script uses curl for HTTPS then.
DIR=/mnt/user/appdata/anilist-sonarr
python3 "$DIR/anilist-sonarr.py" --config "$DIR/anilist-sonarr.conf"
