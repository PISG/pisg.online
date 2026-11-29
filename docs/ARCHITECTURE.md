# Architecture

Everything is generated ahead of time. A visitor only ever downloads static files, so the site is fast and cheap, and
a bug in a generator can never be triggered from the web.

```mermaid
sequenceDiagram
    participant cron
    participant alias as pisg-autoalias.py
    participant per as pisg-periods.py
    participant pisg as ./pisg
    participant users as pisg-users.py
    participant web as Apache
    cron->>alias: every 3 h (flock)
    alias->>alias: nicks with the same authenticated host become one person
    alias-->>cron: aliases.auto.cfg
    cron->>per: cut every channel log into periods
    per-->>cron: slices/, periods.auto.cfg, periods.json, archive.json
    cron->>pisg: read pisg.cfg (+ includes)
    pisg-->>web: output/<channel>[-period].html and output/fr/…
    cron->>users: one pass over every log
    users-->>web: output/u/<nick>.html
```

## Pages and URLs

| Page | File | URL |
| --- | --- | --- |
| Landing | `output/index.html` | `/pisg/` |
| Channel, whole history | `output/<chan>.html` | `/pisg/<chan>` |
| Rolling period | `output/<chan>-day\|week\|month\|year.html` | `/pisg/<chan>-week` |
| Archive month | `output/<chan>-2026-10.html` | `/pisg/<chan>-2026-10` |
| Archive ISO week | `output/<chan>-2026-W47.html` | `/pisg/<chan>-2026-W47` |
| Archive year | `output/<chan>-2026.html` | `/pisg/<chan>-2026` |
| French copy of any of the above | `output/fr/<same>.html` | `/pisg/fr/<same>` |
| Person | `output/u/<nick>.html` | `/pisg/u/<Nick>` (case does not matter) |
| Policy | `output/privacy.html` | `/pisg/privacy` |

Apache hides `.html` and trailing slashes, and serves `/fr/` and `/u/` with a few rewrite rules
([`config/apache.conf.example`](../config/apache.conf.example)).

A channel name becomes a file name with a fixed rule: lowercase, `a-z 0-9 _ -` kept, anything else as `~hex`
(`#C++` → `c~2b~2b`, `dark\side` → `dark~5cside`). Pages, links and the Apache rule all use the same rule, which is why
special characters in nicks work in URLs.

## Periods

pisg has no notion of "last week", so the periods are made by **cutting the logs first**:

* **Rolling pages** (`-day`, `-week`, `-month`, `-year`) are the last 24 h / 7 / 30 / 365 days and are rewritten on
  every run.
* **Archive pages** exist for every finished calendar month (from the first one in the log), every finished year, and
  the last 12 finished ISO weeks. They are written **once** and never rewritten, so a run only pays for what is new.
  `scripts/pisg-periods.py --rebuild-archive` writes them all again, after a change of the layout or the translations.
* A period with no line in it gets no page, and an old rolling page for it is deleted so it cannot show stale numbers.
* Eggdrop logs carry the day in a `--- Sun Nov 29 2026` line at midnight (the day is space-padded: `Nov  1`). ZNC logs
  carry it in the file name, so for ZNC channels a rolling period is made of **whole days**: "day" is today and yesterday.

`periods.json` lists the rolling pages that exist and `archive.json` the archives; the top bar reads them to enable
only the buttons that lead somewhere.

## Languages

`<set Lang="EN,FR">` makes pisg generate each page twice with its own translation tables. English keeps its URL;
French goes into `fr/`. The choice is stored in the browser (`localStorage["pisg-lang"]`), and a first visit from a
French browser is sent to the French page. No cookie is involved.

## Personal pages

`scripts/pisg-users.py` reads the same `Logfile` / `LogDir` blocks as pisg, once, and keeps per person only counts: lines, words,
characters, hours, a week-by-hour grid, months, lines per active day, first and last day, lines per channel, questions,
links, smileys, actions, shouting lines, the longest line, and how often their lines start with another person's nick.
From those the page draws a 12-month calendar, heatmaps, charts, streaks, the rank in each channel and a few badges.
The same run writes `badges.json` (`<page name>` → badge ids); pisg reads it and shows up to three small icons next to a nick
in the rankings, the role cards and the relation map. Badges are decided from counts only (see `badge_ids()`).
Who is who comes from the `<user>` lines of `pisg.cfg` and its includes, so `Nick`, `Nick-` and `Nick_` are one person.
Nick changes (`A -> B`) are replayed per channel exactly like pisg's `NickTracking`, so the name on a channel page
is the name of the personal page.

Rules the script follows:

* at least **20 lines** to get a page; there is no index of the pages;
* `noindex` on every page;
* **no hostmask and no message text** is written;
* only nicks the person **declared** (profile, `pisg.cfg`, `users.cfg`) are listed as "also known as". Nicks merged from
  an authenticated host are counted but never named;
* `ignore="Y"` people and bots get no page, and an old page is deleted at the next run;
* a profile picture is only shown when it is hosted on the site itself.

On a 100 MB log set it writes about a thousand pages in about ten seconds.

## Eggdrop side

| Script | Job |
| --- | --- |
| [`pisg-service.tcl`](https://github.com/PISG/pisg-eggdrop) | `!request` → queue → `!approve` → join, log, write `channels.auto.cfg` |
| [`pisg-id.tcl`](https://github.com/PISG/pisg-eggdrop) | `!id` profiles, approved by ops |
| [`pisg-github.tcl`](https://github.com/PISG/pisg-eggdrop) | `[PISG]` lines from GitHub |
| [`pisg-site-notes.tcl`](../bot/pisg-site-notes.tcl) | `[pisg.online]` lines from this repository's commits |

## Security headers

```
Content-Security-Policy: default-src 'self'; img-src 'self' data: https:; style-src 'self' 'unsafe-inline';
                         script-src 'self' 'unsafe-inline'; connect-src 'self'; base-uri 'self';
                         form-action 'none'; frame-ancestors 'none'
Referrer-Policy: no-referrer
X-Content-Type-Options: nosniff
```

`img-src https:` is there only because people may choose a profile picture hosted elsewhere. Remove `https:` if you
host every picture yourself.

## The kit and the profile card

`layout/sitekit.css` and `layout/sitekit.js` (in PISG) give every page the usual kit of a public site:

* **Light / dark**: `html[data-theme="dark"|"light"]` sets the palette variables of the `modern` theme. A one-line script in
  the `<head>` applies the stored choice before the page is drawn; without a choice the site is **dark**. The slider is added
  next to the language switch. Stored in `localStorage["pisg-theme"]`.
* **Keyboard and screen readers**: a skip link, visible focus outlines, `prefers-reduced-motion`, and an `aria-describedby`
  hint on links that open in a new tab.
* **Notice**: one "no cookies, no tracking" bar, shown once (`localStorage["pisg-notice"]`), linking to `cookies` and `privacy`.
* **Profile card**: links to a personal page carry `class="pu"`. Resting the mouse on one for 0.5 s (or focusing it with the
  keyboard) loads `u/<name>.json` (a few hundred bytes written by `pisg-users.py`: counts, rank and badges, never text) and
  shows a card. `Escape` closes it; touch screens do not open it.
* **Badges** are defined once, in `sitekit.js`; `pisg-users.py` only writes their ids.

Generated pages inline the two files; static pages (`index`, `privacy`, `terms`, `cookies`) load `kit/sitekit.css|js`, which the
cron job copies into the output folder. The static pages carry their own `<head>` snippet for the theme, the generated pages get
theirs from `Pisg::HTMLGenerator`.

## The front page and the commands page

* `site/home.html` (served at `/`) reads `channels.json` (pisg) and `overview.json` (`pisg-users.py`): totals, a 24-hour chart, the last
  30 days, the weekdays and the ten most active people. Hours follow pisg's `TimeOffset`, so they match the channel pages.
* `site/commands.html` (`/undernet/commands`) has one card per command; the cards for `pisginfo`, `pisgbio`, `pisgmerge`, `pisgname`
  and `!request` have inputs and options (sex chips, avatar and link fields with a live check) and build the command to copy.
* The profile commands are served by the **`pisg`** bot (`pisg-profile.tcl` in [pisg-eggdrop](https://github.com/PISG/pisg-eggdrop)),
  never by another bot of the network. They write `/srv/pisg/users.cfg`, which `pisg.cfg` includes.

## Which name is displayed

* Nicks that share an X account are merged by `pisg-autoalias.py` over **all** channel logs, and the group is shown under its busiest nick.
* A person with a profile is shown under the nick of the profile; `pisgname <nick>` picks another of their merged nicks.
* Nick changes in a channel (`A -> B`) are followed by pisg itself (`NickTracking`), which keeps the first nick of the chain.

## Getting around: no dead ends

* **The bar** on every page shows where you are: `pisg.online › Undernet › #channel` (main site, network page, channel), then
  the links that matter (Commands, Docs, GitHub). Generated pages get it from the options `SiteHome="/"`, `NetworkName="Undernet"`
  and `NavLinks="Commands|/commands|Commandes Docs|https://pisg.github.io|Documentation GitHub|https://github.com/PISG"`
  (`Label|address|French label`, spaces in a label written as `_`). The same links end every page.
* **Periods without a page are not links.** The day / week / month / year buttons read `periods.json`; one that has no page is shown
  greyed, not as a dead link.
* **Capitals do not matter**: `/undernet/Quit` redirects to `/undernet/quit` (Apache rule, see `config/apache.conf.example`).
* **The legal pages and the commands page live at the site root** (`/privacy`, `/terms`, `/cookies`, `/commands`); the old addresses
  under `/undernet/` redirect there. `PrivacyUrl="/privacy"` makes every footer point at them.
* A crawl of the site (every internal link, from the front page) is part of checking a release: it should find nothing but 200s.

## Popular channels of the whole network

`pisg-netlist.tcl` ([pisg-eggdrop](https://github.com/PISG/pisg-eggdrop)) sends `LIST >40` to the IRC server once an hour and keeps
the busiest 60 channels: name, number of people, topic. Adult or spam words and an exclusion file keep unwanted channels out;
topics are shown as plain text. `pisg-users.py` (with `PISG_NETLIST=/srv/pisg/network-list.json`) copies the file to
`network.json`, which the network page and the front page show, with a *Stats* button for channels that have a page and a
*Request stats* button (copies `/msg pisg !request #channel`) for the others.
