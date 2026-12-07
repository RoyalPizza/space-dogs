#!/bin/sh
# Runs every headless test: data check, smoke tests, and a full autopilot playthrough.
# Usage: tools/test_all.sh [--quick]   (--quick skips the playthrough)
# Results: build/test_results/<stamp>/*.md and *.json. Exit code 1 if anything failed.
cd "$(dirname "$0")/.." || exit 1
GODOT="${GODOT:-/c/Godot/godot_console.exe}"
TIMESCALE="${TIMESCALE:-6}"
SEED="${SEED:-1}"
NOISE='BUG: Unreferenced|leaked at exit|PagedAllocator|still in use at exit|ObjectDB instances'
failed=0
summary=""

run() {
	name="$1"; limit="$2"; shift 2
	echo "== $name"
	out=$(timeout "$limit" "$GODOT" --headless --path . "$@" 2>&1)
	code=$?
	echo "$out" | grep -E "\[Tests\]|FAIL|SCRIPT ERROR" | grep -Ev "$NOISE"
	if [ $code -eq 124 ]; then
		echo "   timed out after ${limit}s"
	fi
	if echo "$out" | grep -q "SCRIPT ERROR"; then
		code=1
	fi
	if [ $code -eq 0 ]; then
		summary="$summary\n  PASS  $name"
	else
		summary="$summary\n  FAIL  $name (exit $code)"
		failed=1
	fi
}

timeout 300 "$GODOT" --headless --path . --import >/dev/null 2>&1

run "data check" 120 -s res://tools/launch.gd -- res://tests/data/data_check.gd
run "smoke tests" 400 -s res://tools/launch.gd -- res://tests/smoke/smoke_test.gd
if [ "$1" != "--quick" ]; then
	run "autopilot playthrough" 1500 -- --stage 1 --god --autopilot --timescale "$TIMESCALE" --seed "$SEED"
fi

printf "\nSummary:$summary\n"
exit $failed
