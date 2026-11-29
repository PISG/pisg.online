# Deployment

A complete install on a fresh Debian or Ubuntu server. About an hour, most of it waiting for the first pisg run.
Replace `stats.example.org` and `USER`.

## 0. What you need

* a server with 1 GB of RAM or more, a domain, ports 80 and 443
* an IRC bot that logs your channels (Eggdrop, see [pisg-eggdrop](https://github.com/PISG/pisg-eggdrop)) and/or a ZNC
  with the `log` module in energymech format
* Perl 5.20+, Python 3.8+, Apache 2.4

```sh
sudo apt install apache2 perl python3 certbot python3-certbot-apache git
sudo a2enmod rewrite headers ssl
```

## 1. Accounts and folders

Run the bot and pisg as two different users. The bot can write logs but not the site; pisg can read logs but not
talk to IRC. One shared group connects them.

```sh
sudo adduser --disabled-password pisguser
sudo adduser --disabled-password eggdrop
sudo groupadd pisg && sudo usermod -aG pisg pisguser && sudo usermod -aG pisg eggdrop

sudo mkdir -p /srv/pisg/logs /srv/pisg/history
sudo chown -R root:pisg /srv/pisg && sudo chmod -R 2770 /srv/pisg     # group only, setgid
```

> Logs are people's conversations. Nobody outside the group `pisg` may read `/srv/pisg`, your ZNC folders or the
> bots' folders. After a setup, run `sudo find / -xdev -perm -o+r -path '*pisg*' -name '*.log'` and fix what it shows.
> Keep `eggdrop.conf` at mode `600`: it holds the bot's service password.

## 2. PISG

```sh
sudo -iu pisguser
git clone https://github.com/PISG/pisg.git ~/pisg && cd ~/pisg
cp /path/to/pisg.online/config/pisg.cfg.example pisg.cfg    # edit it
cp /path/to/pisg.online/config/optout.cfg.example optout.cfg
touch users.cfg aliases.auto.cfg periods.auto.cfg
mkdir -p output/img && cp /path/to/pisg.online/site/*.html output/
```

Put your avatars in `output/img/` (`basic.png` for people with none, `bot.png` for bots) and edit `pisg.cfg`: your
channels, `SiteName`, `PrivacyUrl`, `TimeOffset`. Then rewrite `output/privacy.html` for your own situation
([PRIVACY-LAW25.md](PRIVACY-LAW25.md)).

First run, by hand, to see errors:

```sh
python3 scripts/pisg-periods.py && ./pisg && PISG_BASE_URL=/pisg PISG_SITE_NAME=stats.example.org python3 scripts/pisg-users.py
```

The first run is the slowest: it writes every archive. Later runs only write what is new.

## 3. The bot (optional but recommended)

Follow [pisg-eggdrop → INSTALL](https://github.com/PISG/pisg-eggdrop/blob/master/docs/INSTALL.md). Then, for website news in
the channel:

```sh
cp bot/pisg-site-notes.tcl ~eggdrop/eggdrop/scripts/         # and: source scripts/pisg-site-notes.tcl in eggdrop.conf
cp scripts/site-announce.sh ~/pisg/scripts/ && chmod +x ~/pisg/scripts/site-announce.sh
cp hooks/post-commit ~/pisg/.git/hooks/ && chmod +x ~/pisg/.git/hooks/post-commit
```

If your site files live in a repository of their own, put the hook there and keep `scripts/site-announce.sh`
reachable from it.

## 4. Apache and HTTPS

```sh
sudo cp config/apache.conf.example /etc/apache2/sites-available/stats.conf     # edit USER and the domain
sudo certbot --apache -d stats.example.org                                       # creates the certificate
sudo a2ensite stats && sudo apache2ctl configtest && sudo systemctl reload apache2
```

Check:

```sh
curl -sI https://stats.example.org/pisg/           | grep -i -E "^HTTP|content-security|referrer"
curl -s  -o /dev/null -w '%{http_code}\n' https://stats.example.org/pisg/u/nobody     # 404
```

## 5. The schedule

```sh
crontab config/crontab.example      # after editing USER and the domain
```

Do **not** build the line with `sed`/`&&` pieces by hand without reading it back: a duplicated `./pisg&&` in a cron line
will run the whole generator several times per slot. `crontab -l` after every change.

## 6. Done: what to look at

| Check | Expected |
| --- | --- |
| `/pisg/` | the landing page with your channels |
| `/pisg/<chan>-week` | a page with the top bar and a Week button highlighted |
| `/pisg/fr/<chan>` | the same page in French |
| `/pisg/u/<nick>` | a personal page for someone with 20+ lines |
| `/pisg/privacy` | your policy |
| `crontab -l` | one `pisg-run` line, one `./pisg` |
