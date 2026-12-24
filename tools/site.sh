#!/bin/sh
# Brings the web page up to date: its pictures, and the pages made from the
# markdown. Needs the landing kit beside this project, and Pillow.
#     sh tools/site.sh          build
#     sh tools/site.sh check    look for out-of-date pages and broken links, and play the cartridge and the sketch
cd "$(dirname "$0")/.." || exit 1
if [ "$1" = check ]; then
    node ../landing-kit/pages.mjs check & all=$!
    for part in play touch hold bag phone; do python3 tools/check_page.py $part & all="$all $!"; done
    bad=0
    for p in $all; do wait $p || bad=1; done
    exit $bad
fi
python3 tools/site_art.py && node ../landing-kit/pages.mjs
