#!/bin/sh
# Renders one cat portrait page. Usage: tools/art-pages/portrait_shot.sh <name>  (e.g. big_tom)
cd "$(dirname "$0")/../.." || exit 1
PORTRAIT="res://art/portraits/$1_portrait_art.gd" ./tools/art_shot.sh res://tools/art-pages/portrait_one_page.gd "$PWD/tools/out/portrait_$1.png" "${2:-0.3}" 2>&1 | grep -E "ERROR|Error|Saved|at: " | head -20
