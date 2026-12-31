#!/bin/sh
# Builds the cartridge: build/pick-and-mix.a26. Needs dasm and python3.
#   sh tools/cart.sh          build
#   sh tools/cart.sh check    build, then play it without a window (tools/check_cart.mjs)
set -e
cd "$(dirname "$0")/.."
mkdir -p build
python3 tools/cart_data.py
python3 tools/report.py tables
log=$(cd cart && dasm pick-and-mix.asm -f3 -v0 -o../build/pick-and-mix.a26 -l../build/pick-and-mix.lst -s../build/pick-and-mix.sym 2>&1) || { echo "$log" | head -40; exit 1; }
echo "$log"
if echo "$log" | grep -qi 'error\|unresolved'; then exit 1; fi
test "$(wc -c < build/pick-and-mix.a26 | tr -d ' ')" = 65536 || { echo "not a 64K cartridge"; exit 1; }
if [ "$1" = check ]; then node tools/check_cart.mjs; fi
