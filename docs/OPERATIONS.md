# Operations

Day-to-day tasks and what to do when something looks wrong.

## Routine

| Task | How |
| --- | --- |
| Approve a channel | in the ops channel: `!pending`, `!approve #chan` or `!decline #chan reason` |
| Remove a channel | the op of that channel types `!remove`; you can `/msg pisg !remove #chan` |
| Add an old log | put `<name>.log` in `/srv/pisg/history/`, then `/msg pisg !rebuild` |
| Leave someone out of the statistics | add `<user nick="X" alias="X_ X-" ignore="Y">` to `optout.cfg`. Their lines and personal page disappear at the next run (≤ 3 h). Answer within 30 days. |
| Delete a profile | the person types `pisgdel`, or you remove their line from `users.cfg` / `profiles.cfg` |
| Announce a change on the website | commit it. The hook says the commit subject in the channel as `[pisg.online] …`. Or: `scripts/site-announce.sh "text"` |
| Rebuild every archive | `python3 scripts/pisg-periods.py --rebuild-archive` then `./pisg` |
| Force a run now | `flock -n /tmp/pisg-run.lock nice sh -c 'cd ~/pisg && python3 scripts/pisg-periods.py && ./pisg && python3 scripts/pisg-users.py'` |

Write the commit subject as a sentence people can read: it goes into the channel as it is.

## Backups before changes

Copy before you edit: `cp -p file file.bak-YYYYMMDD`. The repository's `.gitignore` leaves `*.bak-*` out. Back up
these before touching them: `pisg.cfg`, the Apache site file, `crontab -l > ~/crontab.bak`, `eggdrop.conf`.

## Troubleshooting

| Symptom | Likely cause and fix |
| --- | --- |
| A page returns 404 right after a deploy | `periods.json` lists a page that `./pisg` has not written yet. It appears after the run. |
| A period button is greyed out | that period has no line in it. Expected for quiet channels. |
| The week or month pages are empty for a ZNC channel | ZNC periods are whole days from the file names. Check the files are named `YYYY-MM-DD.log`. |
| Days 1–9 of a month are missing | the day marker is `Nov  1` (two spaces). Make sure you run a `pisg-periods.py` that allows `+` spaces. |
| `Skipped channel #x: Can't opendir …` | the log folder is missing or a symlink points nowhere. Fix the path or remove the block. |
| A channel named like a site page shows the wrong content | its page name clashes with `privacy`, `fr`, `u`, `index`…. Add it to `reserved` in `pisg-service.tcl`. |
| `!request` does nothing | the bot is not in the ops channel, or the queue is full (`pend_max`, `pend_each`). Look for `pisgsvc:` in the bot log. |
| Cron runs the generator many times | open `crontab -l`; a mangled line with repeated `./pisg` is the usual cause. Rewrite it from `config/crontab.example`. |
| A page does not load an avatar | the Content-Security-Policy allows only your site and `https:` pictures; a `http://` picture is blocked. |
| The pages are stale | `ls -l ~/pisg/pisg_cron.log` and `flock -n /tmp/pisg-run.lock true` (a stuck run holds the lock). |

## Security checklist

* `sudo find /home /srv -xdev -perm -o+w -not -type l` returns nothing.
* Log folders and bot folders are not readable by "others".
* `eggdrop.conf` is mode 600; if the service password was ever shown on a screen, a log or a chat, change it.
* No secrets, hostmasks, logs or opt-out lists in a public repository. This one ignores `slices/`, `quebec.log`-style
  log copies, `optout.cfg`, backups and `periods.auto.cfg`.
* Only people you trust are ops in the ops channel.

## Incidents (Law 25)

Keep a short register: date, what happened, which data, who was told, what you changed. If an incident carries a risk of
serious harm, tell the people concerned and the *Commission d'accès à l'information*. A leaked log or a leaked
hostmask list is such an incident.
