#!/usr/bin/env bash
# Headless tests. Usage: tools/test.sh   (GODOT=path to use another Godot binary)
set -euo pipefail
cd "$(dirname "$0")/.."
tools/get_gut.sh
G=${GODOT:-godot}
"$G" --headless --import >/dev/null 2>&1 || true
"$G" --headless -s addons/gut/gut_cmdln.gd -gdir=res://tests -ginclude_subdirs -gexit "$@"
