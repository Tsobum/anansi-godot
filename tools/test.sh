#!/usr/bin/env bash
# Headless tests. Usage: tools/test.sh (everything, one process per file) or tools/test.sh -gselect=test_effects (GUT options)
# GODOT=path uses another Godot binary.
set -uo pipefail
cd "$(dirname "$0")/.."
tools/get_gut.sh || exit 1
export GODOT=${GODOT:-godot}
"$GODOT" --headless --import >/dev/null 2>&1 || true
run() { "$GODOT" --headless -s addons/gut/gut_cmdln.gd -gdir=res://tests -ginclude_subdirs -gexit "$@"; }
if [ $# -gt 0 ]; then run "$@"; exit; fi
export -f run
logs=$(mktemp -d); export logs
one() { # <test file> [recorded game]
  name=$1${2:+.$2}
  ANANSI_GAME=${2:-} run -gselect="$1" >"$logs/$name" 2>&1; code=$?
  # GUT also ends well when a script doesn't load, so ask for its verdict and look for errors
  if [ $code -eq 0 ] && grep -q "All tests passed" "$logs/$name" && ! grep -qE "SCRIPT ERROR|Parse Error" "$logs/$name"; then echo "ok    $name  ($(grep -oE '^Asserts +[0-9]+' "$logs/$name" | grep -oE '[0-9]+') checks)"
  else echo "FAIL  $name"; grep -E "ERROR|Failed\]|at:" "$logs/$name" | awk '!s[$0]++' | cut -c1-900 | head -20; touch "$logs/failed"; fi
}
export -f one
games=$(python3 -c "import json;g=json.load(open('tests/fixtures/html_campaign.json'));print(' '.join(sorted(g,key=lambda k:-len(json.dumps(g[k])))))")
# the longest first, so nothing long is left for the end
{ for f in tests/test_parity.gd tests/test_campaign.gd $(ls tests/test_*.gd | grep -vE 'parity|campaign'); do n=$(basename "$f" .gd); if [ "$n" = test_campaign ]; then for g in $games; do echo "$n $g"; done; else echo "$n"; fi; done; } \
  | xargs -P "$(nproc)" -L 1 bash -c 'one "$@"' _
[ ! -e "$logs/failed" ]
