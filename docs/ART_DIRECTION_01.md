# SCRAP EMPIRE — Art Direction & Visual Production Guide
## Version 0.1 — provisional benchmark, not final art lock

This guide is subordinate to `docs/PROJECT_STATE.md` and informed by `docs/COMPETITOR_STUDY_01.md`.
It defines a consistent production target for the first vertical slice. It does not change the approved six-system gameplay.

## 1. Visual identity

**Target:** stylized industrial realism.

The world should feel like a believable working scrapyard, but remain cleanly readable and achievable for a small independent production.

Balance:
- More mechanical credibility and material richness than toy-like low-poly.
- More visual clarity and controlled composition than photorealistic clutter.
- Strong silhouettes and readable interactables before tiny surface detail.
- A slightly weathered, lived-in workplace rather than a uniformly dirty or abandoned wasteland.

Avoid:
- Flat, uniformly colored primitive shapes as final assets.
- Excessive rust/noise that hides component boundaries.
- High-detail props that compete with the target machine.
- Inconsistent proportions or material roughness between assets.

## 2. Color and material language

Provisional palette:
- Main structure: muted industrial blue, charcoal, aged steel.
- Safety/interaction: safety yellow, restrained orange.
- Rust: warm brown/orange localized to seams, edges, bolts and damaged areas.
- Concrete/ground: neutral warm grey with restrained oil marks and tire wear.
- Copper: recognizable reddish metallic tone.
- Aluminium: cool light grey.
- Rubber/plastic: dark neutral with distinct roughness.

Rules:
- A material category must remain recognizable under normal gameplay lighting.
- Interactive highlights must not permanently recolor the asset or hide its base material.
- Use color plus shape, label or icon; never communicate a critical category through color alone.
- Use roughness/metalness contrast to distinguish painted steel, bare metal, rubber, plastic and oily surfaces.
- Weathering should be localized and motivated: rust at joints, paint wear at edges, oil below engines, dust on horizontal surfaces.

## 3. Asset hierarchy and detail budget

### Tier 1 — hero assets
Must receive the highest quality:
- Diesel generator (first hero machine).
- Player character.
- Dismantling technician.
- Warehouse manager.
- Main dismantling/work area.

Hero assets require:
- Correct silhouette at gameplay distance.
- Clear major forms and mechanical construction.
- Consistent materials and lighting.
- Readable interaction zones.
- A deliberate animation/feedback pass.

### Tier 2 — supporting assets
Examples: workbench, sorting station, storage containers, pallets, barrels, tire stacks, tool racks, lamps, signs and fences.

Requirements:
- Consistent scale and material language.
- Useful silhouettes and clear function.
- Reuse modular pieces where possible.
- Avoid spending hero-asset detail budget on background props.

### Tier 3 — background dressing
Distant scrap piles, secondary debris and non-interactive clutter.
Requirements:
- Low detail and low contrast.
- Must not obscure paths, machine outlines or interaction targets.
- Reuse and variation should be inexpensive.

## 4. Generator benchmark specification

The diesel generator is the first quality benchmark and must remain the first complete machine.

### Outer silhouette
- Readable as a diesel generator from the normal gameplay camera.
- Base/frame, engine mass, alternator and cooling section must be distinguishable.
- Add lifting points, service access, mounting feet and practical industrial details only where they improve recognition.

### Layer hierarchy
1. Outer casing / protective frame.
2. Main engine block.
3. Alternator.
4. Cooling radiator.
5. Secondary details: fuel tank, battery, starter, pulley/flywheel, hoses, labels and fasteners.

### Dismantling readability
- Each removable module has a visible boundary and believable attachment location.
- The selected module highlight is clear but restrained.
- Removal should reveal a cavity, mount, connection or internal surface.
- A part should not simply vanish without a visible detachment/collection beat.
- Internal structure should remain legible after multiple removals.

### Material definition
- Painted steel casing: muted paint, edge wear, localized rust.
- Engine block: dark cast metal with oily/worn details.
- Alternator: copper windings or copper-colored detail, dark casing.
- Radiator: aluminium fins and frame.
- Hoses: matte rubber.
- Battery: hard plastic with clear terminals.

## 5. Character visual standards

Three distinct established roles:

### Player / scrapyard owner
- Practical workwear, safety footwear, gloves and hardhat where appropriate.
- Neutral base colors; silhouette should read as the player.
- Tools may appear during relevant actions, not permanently floating or intersecting the body.

### Dismantling technician
- More technical protective gear and visible tool identity.
- Should read as someone who works directly on machinery.
- Keep a clear silhouette distinct from the player.

### Warehouse manager
- Organized workwear, inventory clipboard/scanner or equivalent role cue.
- Should read as responsible for stock and material movement.
- Avoid giving all NPCs identical clothing with only a nameplate change.

All characters:
- Consistent body proportions, head/hand scale and boot size.
- Consistent shader/material roughness.
- Readable facial/head silhouette at gameplay distance.
- Animation should avoid limb clipping, foot sliding and tool/body intersections.
- Current procedural models are prototypes; do not mistake them for final art.

## 6. Yard composition

Organize the current small yard into visual zones:
1. Intake / inspection approach.
2. Generator dismantling work pad.
3. Sorting and material recovery station.
4. Parts and material storage.
5. Trading / office interaction point.

Rules:
- Use ground markings, signs, fences, containers and prop clusters to communicate zones.
- Keep a clean traversal lane between zones.
- Place the hero generator where the player can approach and orbit it without obstruction.
- Background scrap piles frame the space but do not block sightlines.
- Use a consistent modular environment kit: fence sections, bollards, containers, pallets, barrels, work lights, signs and floor markings.
- Keep the central machine visually dominant.

## 7. Lighting and camera readability

Lighting target:
- Neutral-to-warm daylight as the baseline.
- Soft shadows that ground objects without hiding mechanical recesses.
- Avoid blown highlights on metal and fully black shadows in engine cavities.
- Use localized work lights only as accents, not as a substitute for readable base lighting.

Camera target:
- Existing third-person orbit camera remains the current prototype baseline.
- Do not switch to first-person without a deliberate comparative test.
- Ensure the player can see the selected module, its attachment boundary and the machine's overall state.
- If close inspection needs more detail, test a contextual inspection camera/focus mode rather than globally changing camera perspective.
- Keep camera collision/obstruction and cursor focus predictable.

## 8. UI visual language

The UI should feel like a practical workshop tool, not a generic mobile management overlay.

### Always-visible HUD
- Cash and key progression values.
- Current target/action prompt.
- Compact inventory/stock summary.
- Avoid filling the screen with long paragraphs.

### Contextual inspection panel
- Module name and category.
- Condition/health grade.
- Discovered hidden value.
- Used-part estimate and material recovery estimate.
- A concise recommendation cue, without automatically deciding for the player.

### Disposition panel (future)
- Whole-machine sale estimate.
- Repair/refurbish estimate and cost.
- Dismantle estimated return.
- Display uncertainty/risk where appropriate; estimates must not pretend to be guaranteed outcomes.

### Inventory and ledger
- Separate used parts and raw materials.
- Display quantity, condition/category and estimated value.
- Ledger shows purchase cost, sale income, costs and realized profit.
- Recent transaction history should be scannable.

### Interaction states
- Idle, targetable, selected, inspected, action-in-progress, completed and unavailable states must be visually distinct.
- Button text must describe the action clearly.
- Disabled states should explain why an action is unavailable.
- Keyboard prompts must match actual bindings.

## 9. Effects and animation principles

- Inspection: short scan/highlight pulse, restrained sound and a clear result panel.
- Dismantling: anticipation -> tool contact -> release/detachment -> movement/fall/placement -> inventory confirmation.
- Material recovery: communicate that the part is being destroyed/processed and show the material yield.
- Sale: clear confirmation of amount received and ledger update.
- Upgrade: show the purchased tool/equipment improvement and the changed capability.
- Avoid long, unskippable animations that slow repeated work.
- Audio should reinforce material identity: steel clang, copper/metal ring, rubber thud, tool contact, machinery hum and sale confirmation.

## 10. First vertical-slice visual acceptance checklist

- [ ] Generator silhouette is readable at normal play distance.
- [ ] Four primary modules are distinguishable by shape and material.
- [ ] Removing each module reveals meaningful underlying structure.
- [ ] Materials remain recognizable under different camera angles.
- [ ] Selection highlight does not hide material appearance.
- [ ] Player, technician and warehouse manager have distinct silhouettes.
- [ ] Player tools do not visibly clip through body/hand.
- [ ] Yard zones are understandable without reading long instructions.
- [ ] Main paths and generator are not obscured by props.
- [ ] Inspection and sale UI can be read without covering the target machine.
- [ ] Dismantling feedback has distinct stages and does not feel like instant deletion.
- [ ] Visual performance remains acceptable on the intended minimum PC target (to be defined later).

## 11. Status and next action

This is a **provisional production guide**. It is not a final art-style approval.

Next:
1. Compare the existing prototype screenshots/build against these standards.
2. Improve the generator as the hero asset before making additional machine types.
3. Refine the player, technician and warehouse manager as a consistent character set.
4. Refine yard zoning and the inspection/ledger UI.
5. Only then scale asset production.
