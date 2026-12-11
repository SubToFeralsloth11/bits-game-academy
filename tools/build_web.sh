#!/usr/bin/env bash
# Builds the phone/browser version into build/web (index.html + .pck + .wasm).
# Single-threaded web build (no SharedArrayBuffer, so plain GitHub Pages can host it).
#
# Usage: tools/build_web.sh   (runs Godot through ~/.agents/bin/gt)
set -euo pipefail
cd "$(dirname "$0")/.."
root=$(pwd)
out="$root/build/web"
gt="$HOME/.agents/bin/gt"

mkdir -p "$out"
touch "$root/build/.gdignore" # keep the editor from importing the exported files
rm -f "$out"/index.*
"$gt" godot "$root" --no-cache --timeout 900 -- --headless --import
"$gt" godot "$root" --no-cache --timeout 900 -- --headless --export-release Web "$out/index.html"
ls -la "$out"
