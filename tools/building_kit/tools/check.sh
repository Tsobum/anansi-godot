#!/bin/bash
# Quick look while designing: bakes models side by side and shows each from four corners.   tools/check.sh OUT NAME:TILES:VIEW ...
cd "$(dirname "$0")/.." || exit 1
out=$1; shift; mkdir -p shaders out
cp ../../assets/buildings/surfaces_wet.png surfaces/surfaces.png; cp ../../game/shaders/*.gdshaderinc shaders/
for s in opaque cutout; do sed 's|res://game/shaders|res://shaders|' ../../game/shaders/art_$s.gdshader > shaders/building_$s.gdshader; done
"${GODOT:-godot}" --headless --path . --import >/dev/null 2>&1
printf '%s\n' "$@" | xargs -P 4 -I{} bash -c 'IFS=: read n t v <<<"{}"; tools/godot.sh head bake_building.gd $n $t 2>&1 | grep -E "STAT|ERROR|at:" | sed "s/^/$n: /"'
tools/godot.sh phone around.gd "$out" $(for a in "$@"; do IFS=: read n t v <<<"$a"; echo "$n:$v"; done)
