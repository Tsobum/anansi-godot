#!/usr/bin/env bash
# Screenshots of every view. Usage: tools/shots.sh <folder>
cd "$(dirname "$0")/.."
for v in realm town hero night walls; do
  xvfb-run -a -s "-screen 0 1280x800x24" timeout 100 "${GODOT:-godot}" --audio-driver Dummy --resolution 1280x800 -- "--shot=$1/$v.png" "--view=$v" 2>&1 | grep -E 'SCRIPT ERROR|SHADER ERROR|^ERROR'
done
exit 0
