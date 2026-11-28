#!/usr/bin/env bash
set -euo pipefail
here="$(cd "$(dirname "$0")" && pwd)"
addons="${LEGENDARYMIR_ADDONS:-$HOME/.local/share/LegendaryMir/game/etc/addons}"
[ -d "$addons" ] || { echo "No addons folder at $addons (set LEGENDARYMIR_ADDONS)"; exit 1; }
# zoom_keys was this addon's first name: take it out so the two don't both bind Ctrl +/-.
rm -rf "$addons/zoom_keys"
rm -rf "$addons/better_mouse"
cp -r "$here/better_mouse" "$addons/better_mouse"
echo "better_mouse copied to $addons/better_mouse (type /reload in the game)"
