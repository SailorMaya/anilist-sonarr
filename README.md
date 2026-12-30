# anilist-sonarr

<img src="assets/banner.png" alt="anilist-sonarr">

Imports your [AniList](https://anilist.co) anime lists (watching, planning, …) into [Sonarr](https://sonarr.tv). It works as a drop-in fix for Sonarr's own "AniList List" import, which fails for new shows. You keep configuring everything in Sonarr's UI.

Looking for the current season instead of your own lists? See [anichart-sonarr](https://github.com/SailorMaya/anichart-sonarr).

## Why

Sonarr has a built-in **AniList List** import, but it looks up every show by its AniList ID through Sonarr's metadata server (`anilist:<id>`). For new and upcoming shows that lookup often fails with **HTTP 500**. You add a new show to your Planning list and it never shows up in Sonarr, which defeats the point of the list.

This script reads your AniList list itself, matches each show to TVDB on its own, and adds it through Sonarr's API.

## How it works

1. Set up your AniList lists in Sonarr as usual (*Settings → Import Lists → AniList List*).
2. Put **`[script]`** in the name of each list you want this script to handle, for example `AniList Planning [script]`, and turn off that list's **Enable Automatic Add**.
3. On every run, the script finds those lists and imports them, using **all the settings from that list in Sonarr**:
   - the AniList username, and which list statuses to import (Watching, Planning, Completed, …)
   - which airing states to import (Releasing, Not yet released, Finished, …)
   - root folder, quality profile, monitoring, series type, season folder, tags and "search on add"

   To change something later, edit the list in Sonarr; the script picks it up on the next run. If Sonarr has an AniList login for the list, the script uses it so **private lists** work. Otherwise it reads the public list.

**Matching AniList to TVDB**, in this order:

1. the community mapping from [Fribb/anime-lists](https://github.com/Fribb/anime-lists), downloaded and cached for 20 hours
2. for a new season that isn't mapped yet, the mapping of its prequel or parent show (Sonarr keeps all seasons in one TVDB series)
3. a Sonarr title search, accepting only an exact title match from the right year

**Safe by design:**

- It only ever **adds**; nothing is removed or changed in Sonarr. Removing a show from your AniList list doesn't remove it from Sonarr.
- It skips shows Sonarr already has, shows Sonarr has under a different TVDB entry (matched by title), and anything on Sonarr's **import list exclusions**.
- Films and music videos are skipped (`LIST_SKIP_FORMATS`); films belong in Radarr.
- `--dry-run` shows what it would add without touching Sonarr. With `PREVIEW_ALL_LISTS=true` it also previews AniList lists you haven't marked yet.

Example output:

```
=== run start (DRY RUN, nothing is added)
List 'AniList Planning [script]' (AniList someuser: current, planning): 16 shows
  WOULD ADD  LONA  (tvdb 479765, TV, not_yet_released)
  no TVDB match yet: Wonder Drug (anilist 214872)
  List 'AniList Planning [script]': 1 would be added, 10 already in Sonarr, 0 excluded, 5 not matched yet
=== done: 1 would be added in total
```

Shows it can't match yet are usually brand new announcements; they're picked up on a later run once the mapping catches up.

## Requirements

- Python 3.8 or newer. It uses only the standard library.
- Sonarr v4 (API v3) and its API key
- If your Python has no SSL support, as on Unraid, it uses `curl` for HTTPS instead, automatically.

## Setup

1. Get the script and make a config:

   ```sh
   git clone https://github.com/SailorMaya/anilist-sonarr.git
   cd anilist-sonarr
   cp anilist-sonarr.conf.example anilist-sonarr.conf
   ```

2. In `anilist-sonarr.conf`, set `SONARR_URL` and `SONARR_API_KEY` (Sonarr → *Settings → General*). That's all. Everything else is configured in Sonarr's list settings.

3. In Sonarr, add or open your AniList lists under *Settings → Import Lists*. Put `[script]` in each list's name and turn off **Enable Automatic Add**.

4. Do a dry run and check the output:

   ```sh
   ./anilist-sonarr.py --config anilist-sonarr.conf --dry-run
   ```

5. When you're happy with it, set `DRY_RUN=false` and schedule it to run daily (see below).

The log and the mapping cache go to `~/.cache/anilist-sonarr/`, or to `DATA_DIR` if you set it.

## Running it daily

**systemd user timer:** copy `examples/anilist-sonarr.service` and `.timer` to `~/.config/systemd/user/`, adjust the paths, then:

```sh
systemctl --user enable --now anilist-sonarr.timer
```

**cron:**

```cron
45 6 * * * /path/to/anilist-sonarr.py --config /path/to/anilist-sonarr.conf
```

**Unraid (User Scripts plugin):** put the script and your config in `/mnt/user/appdata/anilist-sonarr/`. Then add a new user script with the contents of `examples/unraid-user-script.sh` and schedule it *Daily*. On Unraid you can use `SONARR_CONFIG=/mnt/user/appdata/sonarr/config.xml` instead of copying the API key. When something is added or a run fails, you get an Unraid notification.

**Docker (no Python on the host):**

```sh
docker run --rm -v "$PWD:/app" python:3-alpine \
  python /app/anilist-sonarr.py --config /app/anilist-sonarr.conf
```

## Good to know

- **Why turn off "Enable Automatic Add"?** With it on, Sonarr still runs its own failing lookup for the list. That's harmless but noisy. The script prints a reminder if you leave it on.
- **Monitoring:** the list's *Monitor* setting decides which episodes get monitored. "Future episodes" means a show that's already airing won't grab its earlier episodes.
- **Several people:** add one AniList list per person in Sonarr, each with its own root folder, tags and profile, and mark each with `[script]`. A show on two lists is added once, with the settings of whichever list comes first.
- **AniList rate limits:** when AniList rate-limits it, the script waits a minute and retries.

## Credits

Made by [SailorMaya](https://github.com/SailorMaya) together with [Claude](https://claude.com/claude-code) (Anthropic), which wrote much of the code. AniList-to-TVDB mapping data comes from [Fribb/anime-lists](https://github.com/Fribb/anime-lists).

## License

[MIT](LICENSE)
