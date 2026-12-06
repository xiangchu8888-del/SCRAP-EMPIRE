#!/usr/bin/env bash
set -euo pipefail

ASSET_DIR="assets/environment/imported"
mkdir -p "$ASSET_DIR"

wget -q --tries=3 --waitretry=2 "https://tevy.dev/models/warehouse/v2/lod0.glb" -O "$ASSET_DIR/steel_warehouse_v2.glb"
wget -q --tries=3 --waitretry=2 "https://tevy.dev/models/factory-hall/v1/lod0.glb" -O "$ASSET_DIR/factory_hall_v1.glb"
wget -q --tries=3 --waitretry=2 "https://tevy.dev/models/abandoned-warehouse/v2/lod0.glb" -O "$ASSET_DIR/abandoned_warehouse_v2.glb"

for asset in "$ASSET_DIR"/*.glb; do
  test -s "$asset"
  printf 'Fetched %s (%s bytes)\n' "$asset" "$(wc -c < "$asset")"
done
