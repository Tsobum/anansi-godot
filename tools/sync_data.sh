#!/usr/bin/env bash
# Copies master data v2 from the HTML game's repo (cloned next to this one) into the Godot project. Usage: tools/sync_data.sh [path to data/v2/json]
set -euo pipefail
cd "$(dirname "$0")/.."
cp "${1:-../anansi/data/v2/json}"/*.json data/v2/
