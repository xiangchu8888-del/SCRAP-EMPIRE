# SCRAP EMPIRE — Environment Art Sample 01
## Industrial scrapyard environment: first in-game production pass

Status: **prototype implementation / awaiting owner visual review**  
Reference: user's supplied SCRAP EMPIRE three-style comparison board, especially the A realistic industrial scrapyard target. This document translates that visual target into a feasible Godot vertical-slice environment kit. It does not lock the final style.

## Visual target

A believable, actively operated small industrial scrapyard:
- grounded concrete/asphalt surfaces with localized oil, tire wear and aggregate;
- a recognizable corrugated-steel workshop/warehouse with a loading bay;
- layered perimeter fencing, posts, impact plates and diagonal braces;
- scrap piles built from recognizable sheet metal, pipe and machine fragments rather than uniform cubes;
- one static excavator silhouette as a scale/context prop;
- neutral daylight and enough contrast to keep the generator and player readable.

The reference board is a quality and composition target, not a claim that the current procedural assets already match its photorealistic finish. We will build and review the environment in tiers rather than attempt a single expensive photorealistic asset drop.

## First pass implemented in the game

In `scripts/game.gd`:
1. **Ground material:** procedural spatial shader with broad concrete variation, medium-scale wear, fine aggregate and restrained oil staining.
2. **Warehouse facade:** corrugated-steel ribs, structural columns, roof beam/overhang, loading-bay recess and shutter slats, side door, window, safety trim, fasteners and a workshop sign.
3. **Fence panels:** filled industrial bays, lower impact plates, horizontal rails, vertical mesh-like bars and alternating diagonal braces.
4. **Scrap clusters:** layered sheet-metal plates in varied sizes/rotations plus short metal pipes to create readable silhouettes.
5. **Excavator prop:** static background machine silhouette with crawler tracks/rollers, upper deck, yellow body, glazed cab, boom, stick, bucket and hydraulic rams. It is environmental dressing only; no vehicle control or simulation is implied.

## Ground surface options now available through the existing A/B/C selector

- **A — Used industrial concrete:** neutral grey concrete, subtle oil marks and moderate aggregate. This is the baseline reference direction.
- **B — Clean modern concrete:** lighter/cooler poured concrete with reduced stain contrast and a cleaner workshop impression.
- **C — Weathered salvage asphalt/concrete:** darker, warmer surface with stronger localized staining and a heavier reclaimed-yard mood.

These are three ground-material treatments, not three complete art styles. The existing selector still changes broader palette/lighting/UI; this pass adds a real surface-material distinction rather than only recoloring the old flat floor.

## Production rules for the next environment assets

- Preserve the generator work pad and clear traversal lanes; environment props must not block access or interaction.
- Hero generator remains the visual focal point. Excavator, warehouse and scrap clusters are background/supporting silhouettes.
- Use painted steel for structural panels, bare steel for fasteners/edges, matte rubber for tracks/hoses, and localized rust only around seams, lower edges and damaged areas.
- Do not add random clutter or uniform noise. Every prop should communicate storage, processing, safety or machinery.
- Prefer modular fence bays, corrugated panels, barrels, pallets, pipes and scrap plates that can be reused.
- Keep the shader inexpensive and test the exported Web build as well as the Godot headless project.

## Acceptance checklist — first pass

- [ ] Ground reads as a material surface rather than a flat color at normal camera distance.
- [ ] A/B/C ground treatments are visibly distinguishable but do not reduce object readability.
- [ ] Warehouse reads as a workshop building with a loading bay, not a single rear wall.
- [ ] Fence perimeter has a complete industrial structure.
- [ ] Scrap clusters read as mixed reclaimed metal, not primitive block piles.
- [ ] Excavator silhouette is recognizable and does not dominate the playable machine.
- [ ] Generator, player and movement lane remain unobstructed.
- [ ] Browser visual test and Pages deployment pass.
- [ ] User reviews the actual running build before the art direction is accepted.

## Next sequence

1. Review this environment pass in the live build.
2. Refine whichever of ground / warehouse / fence / scrap / excavator looks weakest from the user's actual camera view.
3. Produce the next separate three-option sample for character appearance.
4. Continue the seven-stage route in order; local experiments do not replace or reset the route.


## 2026-12-06 — Distinct in-game environment variants (first geometry pass)

The previous A/B/C selector changed mainly the palette, lighting and ground treatment on a shared yard. That was not sufficiently distinct for a meaningful art-direction comparison. Commit `9c08ddffcab395851b171d26535cf1df23bc9b7c` adds three mutually exclusive environment geometry sets:

- **A — Realistic industrial:** exposed steel service canopy, structural columns and beams, industrial work lights, cable reels and rear pipe rack.
- **B — Bright modern:** clean modular processing-hall facade, glazed bays, bright canopy, four color-coded recycling cells and a conveyor line with rollers.
- **C — Rough salvage yard:** irregular salvaged-sheet lean-to, uneven roof plates, dense mixed scrap heaps and rust drums.

The variants are added as separate scene roots and toggled by the existing A/B/C buttons. Shared generator, player, staff, interaction and economy systems remain unchanged. This is still a procedural geometry prototype, not final production art; inspect actual browser rendering for composition, clipping, silhouette and visual differentiation before accepting a direction.


## 2026-12-06 — Authored mesh environment kits (correction pass)

The user rejected the previous A/B/C output because it still read as simple primitive blocks. The earlier geometry groups have therefore been replaced by three imported OBJ mesh kits with separate MTL material libraries. These are distinct scene meshes rather than the earlier set of colored BoxMesh props.

- A: corrugated workshop envelope, steel roof trusses and columns, shutter slats, cable spools and stock.
- B: bright processing hall, arched roof ribs, glazed bays, color-coded sorting cells and conveyor rollers.
- C: irregular salvaged lean-to, patched sheet roof, leaning supports, scrap stock and rust drums.

The runtime selector loads one mesh kit at a time. This pass intentionally concentrates on the environment; characters, shared generator model and UI are not yet redesigned. It remains a prototype mesh pass and must pass Godot import + browser visual validation and then user visual review before acceptance.


## 2026-12-06 — Shared yard prop refinement pass

Code commit `f9d5e843ba2831ddb487ddce620a4c43b9e07d44` upgrades several remaining shared yard assets that still read as primitive placeholders:

- Scrap heaps combine faceted cast-metal fragments, cut pipes and a discarded wheel hub instead of stacks of uniform cubes.
- Storage containers are built from corner castings, frame rails, corrugated sheet ribs, door leaves and locking bars.
- The sorting station uses tapered receiving hoppers with material-specific colors and labels.
- The workbench includes a load-bearing frame, lower braces, pegboard, hanging tools, vise and grinding wheel.
- Yard lights use tapered poles, cantilever arms and formed lamp hoods.
- Perimeter fence bays gain framed posts, wire members and diagonal braces.

This is a supporting shared-prop refinement, not a final environment pass. A/B/C still use distinct imported environment meshes; these common props do not yet make the entire yard independently styled per variant. Check the exact commit's Godot import/runtime validation and Pages browser smoke test, then inspect the result from the normal player camera before claiming visual acceptance.


## 2026-12-06 — Authored facade visibility correction

Follow-up code commit `e40cc0076b6538082c2875775ff32ce2473b5e74` removes the generic visible boundary-wall blocks and rear sign backing that competed with the new A/B/C workshop silhouettes. Invisible collision-only boundaries retain the yard limits, and the yard title is moved above the facade. Validate that the player remains contained and the facade remains visible in the browser build.


## 2026-12-06 — A/B/C foreground environment extension

The follow-up pass extends each style root into the foreground yard so the three options differ beyond the rear warehouse:

- **A — Industrial:** recessed metal service trench with repeated grate bars and pipe cradles.
- **B — Modern:** crisp blue process/pedestrian lane markings, white crossing marks and modular raised curbs.
- **C — Salvage:** fractured reclaimed slab plates and dark tire-rut forms.

These additions are separate geometry under the corresponding A/B/C roots and switch with the existing style selector. They are low-poly prototype assets, not final production models. Common yard fixtures remain shared; the next pass must continue reducing the impression of one shared generic yard while preserving readable functional areas. User review is still pending.


## 2026-12-06 — Distinct A/B/C logistics, sorting and workshop facilities

Code commit `d11ed1be51a6a3f518a0be2b5e9b28b59d44f4ed` removes the prior common storage, barrel, pallet, fence, sorting station, workbench and yard-light props from the shared scene. Each environment style root now owns a separate facility layout:

- **A — Industrial:** framed steel logistics bay, heavy fabrication bench and tool rail, steel receiving skips, mast lights and welded braced perimeter.
- **B — Modern:** modular rack bays, color-coded processing cells, bright inspection island, clean material hoppers, powder-coated perimeter and LED area lights.
- **C — Salvage:** patched lean-to, mismatched timber sorting crates, reclaimed-sleeper workbench, irregular rusty drums, leaning improvised perimeter and bare work lamps.

These are low-poly prototype meshes, not final production assets. The purpose is to create differences in layout, silhouette and construction language, not simply tint the same props. Validate the exact commit in Godot and the exported browser build; visual acceptance remains pending.


## 2026-12-06 — Style-specific salvage clusters

Code commit `56a0120b64eb9ca5627c35d0087c19fe244ee86c` removes the three generic shared scrap piles. The A/B/C scene roots now contain different foreground salvage groupings: A has orderly steel offcuts, B has clean color-separated material bundles on a receiving pallet, and C has irregular crushed sheet and bent pipe. The distinction is in arrangement, silhouette and material-handling language, not a simple tint change. These remain low-poly prototype assets pending in-game review.


## 2026-12-06 — A/B/C ground and apron treatment

Code commit `9764a966b023d974a3702e31b33d43753baafca5` removes the generic shared floor-edge markings and central grey decal. Each style root now creates its own floor language: A has steel deck plates, joints, fasteners and restrained hazard stripes; B has a bright process apron with blue aisle borders and white crossing marks; C has mismatched reclaimed plates, oil stains and timber runners. Only visual meshes changed; the shared floor collision and gameplay boundaries remain untouched. These are still low-poly prototype details awaiting in-game review.


## 2026-12-06 — Independent lighting fixture correction

Code commit `6e520923542146a4885ae2f755ca7a1a05209ac3` corrects fixture geometry after a coordinate/orientation review:

- A pendant cables now hang vertically below the roof truss (the prior 90-degree rotation incorrectly laid the cylinder along the depth axis); warm diffuser faces are visibly emissive.
- B linear LED bars are lowered into the hall instead of intersecting the roofline, with a cool emissive strip.
- C work lamps are mounted on full-height posts below the patched shed roofline, with amber emissive diffusers and matching local light sources.

This is a placement/readability correction, not a claim of final lighting quality. Validate import, browser rendering and actual camera composition before acceptance.
