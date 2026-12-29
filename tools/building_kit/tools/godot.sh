#!/bin/bash
# Runs a Godot script and stops at the first script error: a failed --script otherwise idles forever.
#   tools/godot.sh head|window|phone SCRIPT [ARGS...]     GODOT=path/to/godot
cd "$(dirname "$0")/.." || exit 1
G=${GODOT:-godot}; mode=$1; script=$2; shift 2
log=$(mktemp); trap 'rm -f "$log"' EXIT
run=(); [ "$mode" != head ] && [ -z "$DISPLAY" ] && run=(xvfb-run -a -s "-screen 0 1600x1600x24")
case $mode in head) opt=(--headless);; phone) opt=(--audio-driver Dummy --rendering-method gl_compatibility);; *) opt=(--audio-driver Dummy);; esac
timeout "${LIMIT:-100}" "${run[@]}" "$G" "${opt[@]}" --path . --script "res://tools/$script" -- "$@" >"$log" 2>&1 & p=$!
while kill -0 $p 2>/dev/null; do
	sleep 0.5
	if grep -q "SCRIPT ERROR\|Parse Error\|SHADER ERROR" "$log"; then sleep 1; pkill -P $p; kill $p 2>/dev/null; grep -A3 "ERROR" "$log" | head -40; exit 1; fi
done
wait $p; code=$?
grep "^STAT" "$log" || { echo "no result (exit $code)"; tail -20 "$log"; exit 1; }
exit $code
