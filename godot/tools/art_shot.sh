#!/bin/sh
# Renders an art page to a PNG. Usage: tools/art_shot.sh <page path under res://> <out.png> [seconds]
cd "$(dirname "$0")/.." || exit 1
timeout 60 /c/Godot/godot_console.exe --path . --resolution 1920x1080 -s res://tools/launch.gd -- res://tools/art_shot.gd "$@"
