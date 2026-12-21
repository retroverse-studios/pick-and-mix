#!/bin/sh
# Brings the web page up to date: its pictures, and the pages made from the
# markdown. Needs the landing kit beside this project, and Pillow.
#     sh tools/site.sh          build
#     sh tools/site.sh check    look for out-of-date pages and broken links, and play the sketch
cd "$(dirname "$0")/.." || exit 1
if [ "$1" = check ]; then
    node ../landing-kit/pages.mjs check & a=$!
    python3 tools/check_page.py hold & b=$!
    python3 tools/check_page.py bag & c=$!
    python3 tools/check_page.py phone & d=$!
    bad=0
    for p in $a $b $c $d; do wait $p || bad=1; done
    exit $bad
fi
python3 tools/site_art.py && node ../landing-kit/pages.mjs
