#!/usr/bin/env bash
set -euo pipefail

ASSET_DIR="assets/environment/imported"
TOOL_DIR="${TMPDIR:-/tmp}/scrap-empire-gltf-tools"
mkdir -p "$ASSET_DIR" "$TOOL_DIR"

# Decode Meshopt geometry, dequantize vertex attributes, and convert KTX2/Basis
# textures to PNG so the final GLBs use formats supported by Godot 4.4.1.
npm install --prefix "$TOOL_DIR" --no-save --no-audit --no-fund \
  @gltf-transform/cli@4.2.1 \
  @gltf-transform/core@4.2.1 \
  @gltf-transform/extensions@4.2.1 \
  @gltf-transform/functions@4.2.1 \
  meshoptimizer
cp scripts/prepare_gltf_for_godot.mjs "$TOOL_DIR/prepare.mjs"

wget -q "https://github.com/KhronosGroup/KTX-Software/releases/download/v4.4.2/KTX-Software-4.4.2-Linux-x86_64.deb" -O "$TOOL_DIR/ktx.deb"
sudo apt-get install -y "$TOOL_DIR/ktx.deb"

fetch_and_prepare() {
  local url="$1"
  local name="$2"
  local raw="$ASSET_DIR/$name.raw.glb"
  local decoded="$ASSET_DIR/$name.meshopt-decoded.glb"
  local output="$ASSET_DIR/$name.glb"

  wget -q --tries=3 --waitretry=2 "$url" -O "$raw"
  test -s "$raw"
  node "$TOOL_DIR/prepare.mjs" "$raw" "$decoded"
  "$TOOL_DIR/node_modules/.bin/gltf-transform" ktxdecompress "$decoded" "$output"
  rm "$raw" "$decoded"
  test -s "$output"
  printf 'Prepared %s (%s bytes)\n' "$output" "$(wc -c < "$output")"
}

fetch_and_prepare "https://tevy.dev/models/warehouse/v2/lod0.glb" "steel_warehouse_v2"
fetch_and_prepare "https://tevy.dev/models/factory-hall/v1/lod0.glb" "factory_hall_v1"
fetch_and_prepare "https://tevy.dev/models/abandoned-warehouse/v2/lod0.glb" "abandoned_warehouse_v2"
