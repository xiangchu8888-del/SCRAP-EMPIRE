# SCRAP EMPIRE

A third-person 3D scrapyard dismantling and salvage-business simulator built with Godot 4 (GDScript).

## Current milestone: Prototype 01

A playable greybox proving the first salvage loop:
1. Inspect an abandoned diesel generator.
2. Aim at one of its removable modules.
3. Inspect the selected module to reveal hidden condition and bonus materials.
4. Dismantle the selected module using the on-screen button (or E).
5. Collect recovered materials.
6. Sell salvage for cash.

## Requirements
- Godot 4.x **Standard** (not .NET).
- Renderer: Compatibility.

## Run
Open this folder in Godot and press F5.

## Controls
- WASD: move (optional)
- On-screen directional buttons: move without a keyboard
- NEXT PART: cycle through removable generator modules
- 检测隐藏价值: inspect the selected module before dismantling for bonus materials
- Hold right mouse button and drag: orbit the third-person camera
- E: dismantle the targeted module
- **DISMANTLE TARGET**: clickable dismantle action
- **SELL ALL SALVAGE**: sell recovered materials

See [docs/GAME_DESIGN.md](docs/GAME_DESIGN.md), [docs/ROADMAP.md](docs/ROADMAP.md) and [docs/ACCEPTANCE.md](docs/ACCEPTANCE.md).
