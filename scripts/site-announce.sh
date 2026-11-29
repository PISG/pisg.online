#!/bin/sh
# Queue one line for the bot to say in #pisg, tagged [example.org] (the website, not the PISG project).
#   scripts/site-announce.sh "Privacy policy updated"
# Called by .git/hooks/post-commit with the subject of each commit of this website's repository.
msg=$(printf '%s' "$*" | head -n 1 | tr -d '\000-\037\177' | cut -c1-300)
[ -n "$msg" ] || exit 1
printf '[example.org] %s\n' "$msg" >> /srv/pisg/announce.txt
