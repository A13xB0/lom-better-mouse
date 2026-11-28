#!/usr/bin/env bash
set -euo pipefail
here="$(cd "$(dirname "$0")" && pwd)"
addons="${LEGENDARYMIR_ADDONS:-$HOME/.local/share/LegendaryMir/game/etc/addons}"
[ -d "$addons" ] || { echo "No addons folder at $addons (set LEGENDARYMIR_ADDONS)"; exit 1; }
rm -rf "$addons/zoom_keys"
cp -r "$here/zoom_keys" "$addons/zoom_keys"
echo "zoom_keys copied to $addons/zoom_keys (type /reload in the game)"
