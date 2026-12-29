#!/bin/bash
# Bakes one building, takes pictures of it and puts it in the game:  GODOT=path/to/godot tools/build.sh NAME [tiles wide]
# NAME is <building id>_<tier>, as in buildings/NAME.gd. Pictures land in out/.
cd "$(dirname "$0")/.." || exit 1
set -e
GAME=../../assets/buildings
mkdir -p out surfaces shaders
rm -f out/"$1"_*.res
cp $GAME/surfaces.png surfaces/surfaces.png
for s in opaque cutout; do sed 's|res://game/shaders|res://shaders|' ../../game/shaders/art_$s.gdshader > shaders/building_$s.gdshader; done # one source for both
cp ../../game/shaders/wash.gdshaderinc shaders/
"${GODOT:-godot}" --headless --path . --import >/dev/null 2>&1 || true
LIMIT=300 tools/godot.sh head bake_building.gd "$1" "${2:-1}"
tools/godot.sh phone preview.gd "$1"
for v in near mid far; do [ -f out/"$1"_$v.res ] && cp out/"$1"_$v.res $GAME/; done
