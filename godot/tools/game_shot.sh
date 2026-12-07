#!/bin/sh
# Runs the game windowed and saves a screenshot. Usage: tools/game_shot.sh <out.png> <seconds> [launch options]
cd "$(dirname "$0")/.." || exit 1
out="$1"; seconds="$2"; shift 2
timeout 120 /c/Godot/godot_console.exe --path . --resolution 1920x1080 -- --shot "$seconds" "$out" "$@"
