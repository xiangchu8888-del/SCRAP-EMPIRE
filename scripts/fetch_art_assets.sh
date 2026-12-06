#!/usr/bin/env bash
set -euo pipefail

ASSET_DIR="assets/environment/imported"
TOOL_DIR="${TMPDIR:-/tmp}/scrap-empire-gltf-tools"
mkdir -p "$ASSET_DIR" "$TOOL_DIR"

# glTF Transform decodes Meshopt geometry and converts quantized attributes
# to standard glTF data that Godot 4.4.1 can import.
npm install --prefix "$TOOL_DIR" --no-save --no-audit --no-fund \
  @gltf-transform/core@4.2.1 \
  @gltf-transform/extensions@4.2.1 \
  @gltf-transform/functions@4.2.1 \
  meshoptimizer@1.4.0
cp scripts/prepare_gltf_for_godot.mjs "$TOOL_DIR/prepare.mjs"

fetch_and_prepare() {
  local url="$1"
  local name="$2"
  local raw="$ASSET_DIR/$name.raw.glb"
  local output="$ASSET_DIR/$name.glb"

  wget -q --tries=3 --waitretry=2 "$url" -O "$raw"
  test -s "$raw"
  node "$TOOL_DIR/prepare.mjs" "$raw" "$output"
  rm "$raw"
  test -s "$output"
  printf 'Prepared %s (%s bytes)\n' "$output" "$(wc -c < "$output")"
}

fetch_and_prepare "https://tevy.dev/models/warehouse/v2/lod0.glb" "steel_warehouse_v2"
fetch_and_prepare "https://tevy.dev/models/factory-hall/v1/lod0.glb" "factory_hall_v1"
fetch_and_prepare "https://tevy.dev/models/abandoned-warehouse/v2/lod0.glb" "abandoned_warehouse_v2"
