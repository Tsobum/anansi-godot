#!/usr/bin/env bash
# Fetches the GUT test add-on (not kept in the repo).
set -euo pipefail
cd "$(dirname "$0")/.."
V=9.7.0
[ -f addons/gut/gut_cmdln.gd ] && exit 0
tmp=$(mktemp -d)
curl -fsSL "https://github.com/bitwes/Gut/archive/refs/tags/v$V.zip" -o "$tmp/gut.zip"
unzip -q "$tmp/gut.zip" -d "$tmp"
mkdir -p addons && cp -r "$tmp/Gut-$V/addons/gut" addons/gut
rm -rf "$tmp"
