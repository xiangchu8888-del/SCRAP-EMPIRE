# SCRAP EMPIRE — Camera, Controls & UI/UX Specification
## Version 0.1 — prototype implementation brief

This document operationalizes stages 4 and 5 of the project's seven-stage production route. It is based on the current prototype code and the provisional art guide / competitor study. It does not alter the six established gameplay systems and is not a claim that the proposed UX is already implemented.

## 1. Current prototype audit

### Camera and controls already present
- Third-person camera attached to the player.
- Initial camera local position: (0, 1.9, 6.8); initial pitch: -18 degrees.
- Middle mouse drag rotates; mouse wheel zooms within 4.0–10.0.
- Touch drag rotates the camera.
- WASD and on-screen directional buttons move the player.
- E dismantles the current target; UI buttons inspect, dismantle, recover materials, sell, upgrade and save.
- Interaction ray extends forward from the camera; manual next-part selection is also available.

### Current UX risks observed in code
- Camera orbit rotates the player body on horizontal drag, coupling camera orientation and character facing. This can make movement orientation less predictable.
- Touch drag currently rotates anywhere, with no explicit exclusion for UI controls.
- Zoom is a single fixed-distance change and does not yet adapt to screen aspect or nearby obstruction.
- HUD is built as one fixed-width panel at (18,18); movement controls use a fixed y=520 offset. These may overlap or clip on short viewports.
- Inventory, transaction history, appraisal status and every action button share one vertical stack. The most frequent dismantling actions are not visually separated from economy / save actions.
- Context prompts contain multiple controls in a long sentence; action availability is communicated mainly by disabled buttons.
- No dedicated appraisal, inventory/warehouse, transaction or business-management screen exists yet.

## 2. Camera design baseline

### Decision for the current production phase
Keep third-person as the baseline. Do not switch to first-person merely to imitate a reference game. The camera must make the player, target machine and dismantling interaction readable together.

### Recommended behavior
1. **Exploration / yard view:** maintain a comfortable shoulder-follow distance; the generator and nearby work area should remain visible.
2. **Orbit:** horizontal orbit changes camera/player heading in a predictable way; vertical orbit is clamped to avoid ground clipping and overhead disorientation.
3. **Zoom:** retain a bounded zoom range, but tune the endpoints after browser and desktop play-tests. Zoom should not push the camera inside the player or machine.
4. **Inspection focus:** selecting a module should visually identify it. A future focus action may move to a closer inspection framing, then return to the exploration framing without changing the core third-person model.
5. **Dismantling feedback:** keep the detached component visible during its lift/rotation feedback; avoid camera shake or effects that obscure component boundaries.
6. **Input priority:** UI clicks must never be interpreted as camera orbit or player movement. Touch gestures beginning on interactive UI must not rotate the world.

### Camera acceptance checks
- Player and all four generator modules can be seen at default framing.
- Every module can be selected without the player blocking the target.
- Upper and lower camera pitch limits preserve a useful view of the machine.
- Minimum and maximum zoom remain usable.
- Orbit does not cause unintended dismantling or UI activation.
- Touch UI controls remain clickable without camera movement.

## 3. Control mapping

| Context | Desktop | Touch / browser |
|---|---|---|
| Move | WASD / arrow keys | On-screen directional pad |
| Orbit | Hold middle mouse + drag | Drag in the 3D view |
| Zoom | Mouse wheel | Dedicated zoom controls / supported pinch later |
| Select part | Aim / next-part button | Tap part / next-part button |
| Inspect | Inspect button | Inspect button |
| Dismantle | E or dismantle button | Dismantle button |
| Pause / release cursor | Esc | Visible pause/menu control (future) |

Rules:
- Keep keyboard shortcuts discoverable in context.
- Do not require a middle mouse button for essential actions; visible UI buttons remain available.
- Never rely on color alone for target or material status.
- Destructive material recovery must be visually and textually distinguished from intact used-part dismantling.

## 4. UI information architecture

The current prototype may remain a compact vertical slice, but its information should be separated into five clear groups:

### A. Persistent HUD
- Cash.
- Current tool level.
- Realized cumulative profit.
- Small inventory summary / capacity indicator when capacity exists.
- Current objective or concise contextual prompt.

### B. Appraisal / selected-machine panel
- Machine identity and acquisition cost.
- Selected module name and condition.
- Inspection status.
- Hidden resource findings after inspection.
- Estimated used-part value versus material recovery value.
- Clear distinction between estimate and realized sale proceeds.

### C. Dismantling action area
- Current target and target state.
- Inspect action.
- Recover intact used part action.
- Destructive material recovery action, marked as destructive.
- Dismantling sequence / integrity consequence explanation.
- Context-sensitive disabled state with reason, not only a grey button.

### D. Inventory / warehouse
- Used parts and their condition/integrity.
- Raw materials grouped by category.
- Per-item quantity and estimated value.
- Sale actions separated from dismantling actions.
- Future warehouse sorting and storage interactions belong here, not in the persistent HUD.

### E. Transactions / business ledger
- Acquisition cost.
- Repair/processing/tool costs when implemented.
- Whole-machine, used-part and material revenue as separate entries.
- Realized net profit.
- Transaction history with clear income/cost signs.
- Upgrade purchase and resulting benefit.

## 5. Layout and responsive behavior

### Desktop baseline
- Compact persistent HUD in a corner with a readable maximum width.
- Contextual appraisal/action panel near, but not covering, the selected machine.
- Economy and inventory screens opened on demand rather than permanently displaying every control.
- Keep the central play area unobstructed.

### Short / narrow viewport and web build
- Use viewport anchors and containers rather than fixed y coordinates.
- Allow panels to scroll when content exceeds available height.
- Keep movement controls in a safe lower corner with enough spacing from action panels.
- Avoid overlapping the target prompt, movement controls and sale buttons.
- Validate at a wide desktop ratio and a short landscape ratio before considering the layout accepted.

### Visual hierarchy
1. Current machine / selected part.
2. Primary contextual action.
3. Critical condition and value information.
4. Cash / profit summary.
5. Secondary economy, history and save controls.

Use industrial blue/charcoal surfaces, restrained safety-yellow/orange for active states, and material-specific colors with labels/icons. Maintain legible contrast and consistent spacing.

## 6. Interaction feedback standards

- Targeted module: clear outline/highlight plus name; highlight must not hide its base material.
- Inspected module: persistent inspected state and readable findings.
- Action success: short visual response and concise text confirmation.
- Invalid action: explain why it is unavailable.
- Destructive action: explicit wording and clear consequence before activation.
- Sale: show estimate before sale and actual proceeds after sale.
- Upgrade: show cost and exact benefit before purchase.
- Save/load: show success/failure feedback.
- Avoid long repetitive click/hold sequences; every repeated dismantling action should provide meaningful feedback.

## 7. Implementation sequence

1. Fix responsive layout foundations and separate primary actions from economy controls without changing gameplay rules.
2. Make target selection and action availability clearer.
3. Prevent UI-originated mouse/touch events from affecting camera orbit.
4. Tune camera orbit/zoom and verify the player-machine framing.
5. Add focused appraisal and inventory/ledger panels after the core layout is stable.
6. Run headless CI and web export after each code change; separately record human visual/play testing when performed.

## 8. Explicit non-goals for this pass
- No first-person camera conversion.
- No new machine types.
- No change to the six gameplay systems or their economic rules.
- No full warehouse/logistics management implementation.
- No claim of final production UI or completed GUI acceptance based only on CI.
