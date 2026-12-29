#!/bin/bash
# Bakes one building, takes pictures of it and puts it in the game:  GODOT=path/to/godot tools/build.sh NAME [tiles wide]
# NAME is <building id>_<tier>, as in buildings/NAME.gd. Pictures land in out/.
cd "$(dirname "$0")/.." || exit 1
set -e
GAME=../../assets/buildings
mkdir -p out surfaces
cp $GAME/surfaces.png surfaces/surfaces.png
"${GODOT:-godot}" --headless --path . --import >/dev/null 2>&1 || true
LIMIT=300 tools/godot.sh head bake_building.gd "$1" "${2:-1}"
tools/godot.sh phone preview.gd "$1"
cp out/"$1"_{near,mid,far}.res $GAME/
