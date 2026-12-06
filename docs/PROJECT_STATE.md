# SCRAP EMPIRE — Project Continuity & Current State

> This file is the continuity source of truth for future development sessions. Read it before proposing changes or continuing implementation. Do not ask the user to repeat decisions already recorded here.
> Last audited: 2026-12-06
> Latest documentation: rolling updates recorded in the newest dated section below
> Repository: https://github.com/xiangchu8888-del/SCRAP-EMPIRE
> Current audited code commit: a12a494e5eb567ede565584c908cda72974a2144

## 1. Collaboration contract

- The user is the product owner and does not program. The assistant is responsible for carrying out implementation in the GitHub repository, committing changes, checking CI/deployment, reading failure logs and fixing failures.
- The user can play-test builds and provide product feedback. Do not make the user write code or type confirmation phrases to continue routine work.
- Continue rolling development while CI is running when appropriate; do not unnecessarily wait before doing unrelated development. Never claim a build is ready until the relevant CI and deployment have passed.
- Distinguish automated headless validation from actual visual/browser/mouse play-testing. Never claim a GUI play-test unless one was actually performed.
- Keep the game UI in Simplified Chinese.
- Preserve established design decisions. Do not re-open settled decisions or replace the core gameplay without an explicit user request.
- Give concise status reports with commit, CI/deployment status, playable URL and limitations.
- Repository is **xiangchu8888-del/SCRAP-EMPIRE**. Do not use or modify **xiangchu8888-del/demo**.

## 2. Product vision and commercial direction

- Title: SCRAP EMPIRE / 废品帝国.
- A single-player 3D scrapyard recycling, mechanical dismantling and business-management simulator for PC, planned for Steam.
- Commercial direction discussed: overseas independent-game market, paid premium / buy-to-play product. Do not silently change to free-to-play or mobile-first.
- Player fantasy: start with a small scrapyard, source discarded machines, assess hidden value and mechanical condition, decide whether to sell intact, refurbish or dismantle, recover and trade used parts/materials, reinvest profits, and grow into a professional salvage business.
- User's capability/workflow: non-programmer; expects the assistant to handle technical implementation and GitHub workflow directly, while the user reviews the playable result and guides creative/product decisions.

## 3. Established core gameplay — preserve as the design baseline

The six linked systems were explicitly established as the game's core innovation foundation:

1. **Mechanical appraisal and hidden value** — machine/module condition, damage and hidden recoverable value are not fully known before inspection.
2. **Disposition decision** — sell the whole machine, repair/refurbish and resell it, or dismantle it. These options should compete economically.
3. **Dismantling sequence and component integrity** — dismantling order, tool quality and handling affect efficiency and the condition/value of recovered parts.
4. **Independent used-part economy** — usable components can be inspected, valued and sold individually rather than being automatically reduced to scrap.
5. **Material sorting and sale** — unusable parts can be processed into material categories (e.g. steel, copper, aluminium); material categories have different values and should reward sorting.
6. **Transaction ledger and upgrades** — acquisition costs, sale revenue, processing/operating costs and realized profit are tracked; profits fund tool/equipment upgrades and business growth.

### The intended connected loop

Source/auction/acquire -> inspect/appraise -> choose whole resale OR repair/refurbish OR dismantle -> dismantle in a strategic order -> recover used parts and/or process damaged parts into materials -> sort and sell parts/materials -> calculate realized profit -> upgrade tools/equipment and expand yard -> source more valuable machines.

### Important gameplay relationships

- Appraisal informs the disposition decision.
- Disposition determines whether the machine remains intact, enters repair, or enters dismantling.
- Dismantling sequence and tool quality affect component integrity.
- Component integrity influences second-hand part valuation.
- Damaged/unusable components can become material recovery inputs.
- Sorting determines material categories and their sale value.
- The transaction ledger reveals actual profit after acquisition and processing costs.
- Upgrades improve future dismantling capability and access to more valuable machinery.

Do not simplify this into a generic loop that omits the decision branches or the links between systems. Do not present all six as fully implemented merely because the design is established.

## 4. MVP scope and boundaries

- First playable vertical slice: one compact scrapyard and one old diesel generator.
- Demonstrate inspection, module selection, dismantling, recovery, sale and profit feedback.
- Current generator has four primary removable modules: steel casing, diesel engine block/mixed metal, copper alternator and aluminium radiator.
- Keep dismantling readable and satisfying; **do not** build screw-by-screw or fully realistic physics simulation.
- Planned later machine families include electric motors, diesel generator variants, motorcycles, cars, compressors and forklifts.
- Explicitly out of initial scope: multiplayer, open world, full realistic physics dismantling, aircraft and ship content. Large industrial machines/aircraft/ships only after the core loop is proven.
- Keep the first playable scope small; expand content only after the core loop and presentation standards are solid.

## 5. Reference games and originality boundary

The user asked to study these three comparable games:
- Junkyard Simulator
- Recycling Center Simulator
- Ship Graveyard Simulator 2

The user explicitly set the boundary: **innovate our gameplay; other aspects can be referenced/adapted**, including art direction, presentation quality, camera, interaction, UI/UX, environment composition and production polish. Do not copy their core gameplay wholesale. The initial structured competitor review is completed in `docs/COMPETITOR_STUDY_01.md`; continue to distinguish sourced observations from our own decisions.

## 6. Visual and interaction decisions already discussed

- 3D scrapyard setting; prototype camera is third-person with orbit/zoom.
- Existing prototype art pass is bright, stylized low-poly industrial with readable silhouettes, restrained weathering, and distinct material colors. This is a prototype direction, not yet a fully approved final art bible.
- Chinese UI.
- Player character, dismantling technician and warehouse manager were explicitly selected for differentiated character design. The prototype has procedural placeholder/stylized representations of the worker, technician and warehouse manager; these are not final production character assets.
- Existing control experiments: WASD movement, middle-mouse drag camera orbit, wheel zoom, touch drag orbit, on-screen movement buttons, module selection and interaction buttons. Final input/camera design still needs competitor review and user-facing polish.
- Do not assume final UI, final camera, final art style, character proportions or asset quality are locked unless a later explicit user decision records it.

## 7. Current repository and implementation audit

Latest audited main commit:
- `74fb237e9a908fc2fca6b1da3b92c75b41e4fd83` — `feat: improve generator mechanics and dismantling feedback`
- Main game script: `scripts/game.gd` (runtime-built scene; approx. 66 KB at audit)
- Main scene: `scenes/main.tscn`
- Godot project: `project.godot`

### Implemented in the current prototype (code audit)

- Procedural scrapyard environment: ground, boundaries/fencing, sorting station props, workbench, containers, barrels, pallets, tire stack, scrap piles, lights and yard signage.
- Player CharacterBody3D, third-person camera, interaction ray, movement, camera orbit and zoom.
- Player procedural workwear character with animated limbs, movement/action motion and a held adjustable wrench visual.
- Two differentiated NPC prototypes: dismantling technician and warehouse manager.
- Diesel generator with four removable modules and additional visual mechanical details (fuel tank/cap, battery/terminals, starter motor, flywheel/pulley, service label and fasteners).
- Module targeting/selection and pre-dismantling inspection; inspection reveals health/condition and hidden material bonus.
- Full dismantling into used parts with component-integrity valuation.
- Destructive material recovery path for converting selected modules into raw material.
- Separate sale paths for whole generator (subject to no prior dismantling), used parts and recovered materials.
- Tool upgrade levels and upgrade cost/part-integrity bonus.
- Cash, inventory, transaction history and realized-profit ledger; generator acquisition cost is included in profit accounting.
- Save/load to `user://scrap_empire_save.json`.
- Dismantling lift/rotation feedback, material recovery shrink/compression feedback and inspection tint feedback.
- Simplified Chinese UI strings and bundled/downloaded Chinese font in CI pipeline.

### Not yet implemented or not yet proven complete

- Actual auction/market sourcing and acquisition flow (the prototype currently has a fixed generator purchase-cost accounting value; that is not a full auction system).
- Repair/refurbishment gameplay branch and repaired-machine resale.
- A complete physical/interactive material sorting workflow; current code has sorting-station props and material inventory/sale, but props alone do not mean the full sorting system exists.
- Full warehouse/logistics/staff management and distinct functional NPC jobs.
- Broad machine catalogue and progression/unlock content.
- Final production-grade models, rigging, animation, VFX, audio and polished UI.
- Formal Steam packaging, store assets, pricing, localization and release readiness.
- Full acceptance testing by a human in the Godot editor/browser. CI passing is not equivalent to visual play-testing.

## 8. Recent implementation history (newest first)

- `74fb237` — generator mechanical details and dismantling feedback: additional engine details, held animated wrench, dismantling/recovery animations and inspection visual feedback.
- `115f806` — acquisition cost included in realized-profit ledger.
- `fd8e618` — realized operating profit and transaction ledger.
- `baf2156` — generator appraisal, part integrity, sales and tool upgrades.
- `0cca266` — distinct technician and warehouse staff characters.
- `2f43a82` — industrial yard and generator visual polish.
- `6895687` — worker outfit and safety gear.
- `718a4f4` — worker walk cycle and dismantling motion.
- `ce287ad` — worker details and sorting/repair-yard props.
- `376bb5c` — camera orbit changed to middle mouse.
- `cb06692` — storage containers, barrels, pallets and fence details.
- `f425b90` — web camera drag reliability and touch orbit.
- `72fc1d8` — bright low-poly scrapyard look and worker safety gear.
- Earlier commits established clickable movement/part selection, free mouse cursor, Chinese localization/font and hidden-value inspection.

## 9. Current CI and deployment state at audit

For commit `74fb237e9a908fc2fca6b1da3b92c75b41e4fd83`:
- Godot CI run `47547787847`: **success**. Import/parse and brief headless run passed.
- Web export/deploy run `47547787758`: **success**. Web export, artifact upload and Pages deployment passed.
- Playable web URL: https://xiangchu8888-del.github.io/SCRAP-EMPIRE/
- Actions: https://github.com/xiangchu8888-del/SCRAP-EMPIRE/actions
- This confirms pipeline success, not actual visual/browser play-test.

## 10. Documentation debt discovered

The repository's existing `docs/GAME_DESIGN.md`, `docs/ROADMAP.md`, `docs/ACCEPTANCE.md` and README are stale relative to the code and the six-system design:
- Existing GDD still describes only the early generator loop and says save/progression are out of scope.
- Existing roadmap marks inspection and some early features incomplete despite current code implementing more.
- README still describes a much earlier prototype and English control labels.
- Acceptance checklist is an early P01 checklist and has not been expanded to cover appraisal, parts, material recovery, profit ledger, upgrades and persistence.
Future work should reconcile these documents against actual code and approved design decisions rather than treating old docs as the current truth.

## 11. Seven-stage route — execution order

Do not restart or redesign the six gameplay systems. Execute the user's seven stages in order and record deliverables before moving on:
1. Positioning/core experience — established.
2. Competitor research — initial study completed.
3. Art-style baseline — working production baseline defined; implement and visually validate the generator, three roles and yard.
4. Camera/control design — finish camera and input acceptance, including framing, orbit, zoom and touch/UI priority.
5. UI/interaction design — finish HUD hierarchy and contextual appraisal, dismantling, inventory and ledger flows.
6. Detailed gameplay — turn the six linked systems into executable rules, data, decision comparisons and balanced progression.
7. Production standards/roadmap — consolidate the vertical-slice acceptance criteria and dependency-ordered development plan.

Do not skip ahead to broad machine content while stages 3–5 remain unaccepted. The user is the product owner; the assistant should execute routine implementation without asking for repeated permission.

## 12. Latest work completed — competitor study

- Added `docs/COMPETITOR_STUDY_01.md` in commit `269629d8016ac19ab3b1c6cec764e0acfa1250a1`.
- Reviewed Junkyard Simulator, Recycling Center Simulator and Ship Graveyard Simulator 2 using Steam product pages, official community updates, screenshots and independent/player reviews.
- Findings: borrow scrapyard atmosphere and clear machine affordances from Junkyard Simulator; material color coding, production flow and storage readability from Recycling Center Simulator; layered dismantling, tool identity and removal feedback from Ship Graveyard Simulator 2.
- Risks identified: activity sprawl, repetitive sorting/grind, fiddly hitboxes, and repetitive dismantling without meaningful variation.
- Proposed (not yet final-approved) visual benchmark: stylized realism with readable mechanical forms, controlled weathering, clear material separation, distinct player/technician/warehouse roles, functional yard zones, compact HUD and contextual inspection/ledger panels.
- The six established gameplay systems remain unchanged. Next phase: build visual reference/art benchmark around the existing generator, three roles and yard; then tune camera/UI. After visual standards, implement the missing acquisition/auction and repair/refurbishment branches in dependency order.

## 13. Latest work completed — visual production guide

- Added `docs/ART_DIRECTION_01.md` in commit `deec960ebc8f31d53612b0a06e5389e817d23b78`.
- It defines a provisional stylized-industrial-realism target, palette/material language, asset tiers, diesel generator benchmark, three character role standards, yard zones, lighting/camera readability, UI visual language, effects and vertical-slice acceptance checks.
- This guide is explicitly provisional, not a final art-style lock. Current prototype remains the implementation baseline; use the guide to evaluate and improve it rather than assuming every visual standard is already achieved.

## 14. Continuity rules for future assistant sessions

Before every substantial answer or development task:
- Read this file and the latest relevant project docs/code.
- Check the current main commit and Actions when reporting status.
- Identify whether a point is (a) an approved design decision, (b) implemented code, (c) a prototype placeholder, or (d) an open proposal.
- Do not ask the user to reconfirm already established core gameplay.
- If a new suggestion conflicts with this file, explain the conflict and ask only if a genuine product decision is required.
- Update this continuity file whenever the user makes a material product decision or a substantial implementation milestone changes project state.


## 15. Seven-stage production route adopted

The user provided a seven-stage production roadmap and instructed that ongoing development follow it:
1. Game positioning and core experience.
2. Competitor research.
3. Art-style baseline.
4. Camera and control design.
5. UI and interaction design.
6. Detailed core gameplay design.
7. Production standards and development route.

Status mapping:
- Stage 1 established in the product vision and six-system gameplay baseline.
- Stage 2 initial structured study completed in `docs/COMPETITOR_STUDY_01.md`.
- Stage 3 provisional art guide exists in `docs/ART_DIRECTION_01.md`; visual benchmark still needs validation and final art lock.
- Stages 4–5 are being specified in `docs/CAMERA_UI_UX_01.md`; current third-person camera and fixed-position HUD are prototype implementations, not final acceptance.
- Stage 6 has an established six-system foundation; executable rules and missing branches still require detailed design.
- Stage 7 requires a consolidated acceptance standard and dependency-ordered production plan.

## 16. Latest work — camera, controls and UI/UX audit

- Audited current `scripts/game.gd` camera, input, target selection and interface construction.
- Confirmed third-person camera, middle-mouse orbit, wheel zoom, touch orbit, WASD/on-screen movement, module selection and action buttons are implemented.
- Identified fixed-position HUD / movement controls, stacked economy and action controls, and touch-drag/UI interaction boundaries as UX risks.
- Added `docs/CAMERA_UI_UX_01.md` as a version 0.1 implementation specification. It preserves the third-person baseline and six gameplay systems; it is not a claim that the proposed UX has been implemented or visually accepted.
- Next implementation step: responsive UI foundations and input-priority safeguards, followed by camera tuning and contextual panels. Keep the user-facing web build and CI status accurate; do not claim GUI testing without performing it.


## 17. Latest implementation — responsive prototype HUD foundation

- Code commit: `4ab0d14f03f1f09acf94dce65400b00838a83cd6` (`feat: improve responsive prototype HUD layout`).
- Replaced the HUD's unbounded fixed-height vertical stack with a viewport-sized panel containing a vertical ScrollContainer; the panel height is capped relative to the viewport and has a desktop maximum.
- Anchored movement controls to the lower-left viewport edge instead of a fixed absolute y coordinate.
- Anchored the contextual prompt to the lower center with width constrained relative to viewport width.
- Added a touch-drag guard so a touch gesture over a hovered UI control does not orbit the world camera.
- This is a foundational layout improvement, not a completed UI redesign. It has not been visually verified at multiple resolutions or on a touch device.
- Initial workflow lookup immediately after the code push returned no associated runs yet; check again before reporting final CI/deployment status.


## 18. Latest work — seven-stage execution resumed

- The user clarified that the seven-stage image is the decided production process and instructed the assistant to develop by following it, not merely describe a plan.
- Re-audited current project state, competitor study, art guide, camera/UI spec, latest commits and Actions.
- Confirmed Stage 1 is established; Stage 2 has an initial structured study; Stage 3 had only a provisional guide; Stages 4–5 already have a v0.1 spec and a responsive HUD foundation in code commit `4ab0d14`.
- Updated `docs/ART_DIRECTION_01.md` to version 0.2 with a working production baseline: shared palette, PBR metallic/roughness ranges, daylight/lighting requirements, character role readability and a stage handoff. This is a production target, not a claim that the prototype has passed visual acceptance.
- Next execution is Stage 3 implementation/visual validation, then Stage 4 camera/control acceptance, then Stage 5 UI/interaction acceptance. Only after those should detailed Stage 6 gameplay design be advanced.
- Latest game-code commit at this audit remains `4ab0d14f03f1f09acf94dce65400b00838a83cd6`. Its Godot CI passed; its deploy workflow was cancelled by a subsequent push. A later documentation-only push triggered successful Godot CI and web deployment; verify the newest runs before reporting the current deployed build.


## 19. Stage 3 implementation — generator material pass

- Code commit: `4162a4b27796b841a8c0cbc5e954d0db9dae6c6a` (`art: distinguish generator module material response`).
- Updated the four removable generator modules to use separate metallic/roughness responses matching the art baseline: painted steel casing, cast engine metal, copper alternator and aluminium radiator.
- This is a focused first implementation of the art standard; it does not claim the full generator, characters or yard have passed visual acceptance. Check the new Godot CI and web deployment before treating the build as playable.


## 20. Collaboration workflow reaffirmed and current art subtask

The user explicitly reaffirmed that the seven-stage process and the following execution method are essential and must survive all small changes/new experiments:
- Keep the seven-stage route as the persistent project backbone; a local experiment never replaces or resets it.
- Break the active stage into small concrete sub-items.
- For each sub-item, create several genuinely different versions/options (normally at least three) and show them to the user.
- Do not unilaterally choose a visual/product direction. Wait for the user's selection or requested mix before treating an option as approved and implementing that specific look.
- After selection, record the decision, implement it in Godot, validate CI/deployment, and move to the next sub-item. Keep the project state and stage index current.
- Do not re-ask settled decisions or make the user manage routine implementation. Keep responses concise and action-focused.

Current active position: Stage 3 — Art-style baseline. First sub-item: diesel generator overall visual design. Three concept directions A (classic industrial), B (modern modular), and C (heavy modified salvage) have been prepared and recorded in docs/ART_DIRECTION_01.md. They are options, not approved designs. The existing game remains on its current prototype appearance until the user selects or requests a combination. Next after generator selection/implementation: three character appearance option sets, then yard/environment, materials and lighting.

Latest verified code commit: 4162a4b27796b841a8c0cbc5e954d0db9dae6c6a; its Godot CI run 47621340764 succeeded. Its deploy run 47621340779 was cancelled by a later push. Documentation commit 7ae38c5e0c14fb5ceef6294afd811acae555056a has Godot CI 47621355273 and web deployment 47621355256 both successful. The successful documentation deployment does not prove that the newer generator material code was included in the deployed build; trigger/check a deployment for the code commit when implementing the selected generator direction.


## 21. First-machine direction — reference research extended

- User accepted the recommendation to use a compact electric motor as the first teaching machine and asked to continue competitor/reference research.
- Extended `docs/COMPETITOR_STUDY_01.md` with evidence from Ship Graveyard Simulator 2's small tutorial workpiece, Recycling Center Simulator's one-machine-to-first-sale onboarding sequence, and Junkyard Simulator's contextual machine tutorials.
- Technical motor references support a compact induction motor assembly with terminal box, end shields, rotor/shaft, stator/windings, bearings and cooling fan. For our game this is simplified to 3–4 meaningful groups, not bolt-level teardown.
- Three concept directions prepared for the first motor: A enclosed industrial blue cast-iron motor; B open-frame exposed mechanical motor; C reconditioned silver-grey motor with yellow guard. These are unapproved options. The generated concept board is illustrative only and is not a game asset.
- Current seven-stage position remains Stage 3 (art-style baseline), first-machine asset subtask. The seven-stage route and option-first collaboration method remain unchanged. After selecting the motor direction, implement it as the first machine, then continue character/yard art options; do not forget the wider stage sequence because of this first-machine scope adjustment.


## 22. In-game art-style comparison build

- The user clarified the Stage 3 goal: establish the overall art presentation across environment, machines/objects, people, materials/lighting and UI before proceeding with deeper dismantling design or expanding machine content.
- The user asked to experience the three candidate art styles inside the actual playable game, not only as concept images.
- Implemented code commit: `ffd778c005681af9afd3e17cdb53308ca0ed5516` (`feat: add three playable art style variants`).
- Added three in-game style selectors to the HUD:
  - A — realistic industrial: more restrained/desaturated colors, neutral workshop lighting and dark industrial HUD.
  - B — bright modern industrial: brighter/cooler colors, stronger ambient fill and light HUD.
  - C — weathered rugged salvage: darker warm/rust-biased palette, warmer directional light and rugged dark HUD.
- The variants reuse the same yard, generator, player/NPCs, objects, controls and gameplay. Switching is intended to change presentation only, allowing a fair side-by-side play comparison.
- The style switcher derives each variant from saved baseline material colors rather than repeatedly recoloring an already modified version.
- This is a first in-game art-direction comparison pass, not a final production art lock. The procedural geometry and placeholder characters remain unchanged in shape; the comparison primarily changes material palette/PBR response, lighting and HUD treatment.
- Godot CI run `47628264093` and Pages deployment run `47628264137` were created for the code commit and were still running at the time this entry was prepared. Do not claim validation/deployment success until checked.
- Next: check both workflows; fix any parse/runtime/export errors. Once deployed, ask the user to compare A/B/C in the same playable build. Record the selected/fused style as the Stage 3 art baseline, then continue with separate environment, machine, character, prop and UI sample refinements. Do not jump to Stage 4 until Stage 3 visual baseline is accepted.


## 23. Blank web build diagnosis and startup/CI repair

- User supplied a screenshot of the published Pages build showing only a dark blank canvas. This was a real startup failure; the user was not asked to troubleshoot.
- Investigation of Godot CI run `47628298287` logs revealed three script parse errors in `scripts/game.gd`: calls to nonexistent `get_viewport_rect()` at lines 735, 868 and 870. The CI job had misleadingly concluded success because Godot returned exit code 0 despite printing script parse errors.
- Root cause fixed in commit `2d446b50216cfd2cd7bf7b713d8cdca62588afa7`: replaced those calls with `get_viewport().get_visible_rect().size`.
- CI strengthened in commits `a6890f9bbf7c247a4047c1ad4689fbdbe9a4f23e` and `e16ab06309523bb1ef796041f3e7e67fc0140403`: both editor import and brief runtime smoke test now inspect Godot output for script/parse/project errors and fail the workflow if any are present.
- Pages deployment validation strengthened in commits `360a875fe7e78d7ce5496e5011fdf1e85cb70c1e` and `8170485d513f662c73b282839130ab161e8d825e`: deployment now validates project scripts and performs a brief startup smoke test before export/publish, rejecting broken builds.
- The earlier CI and Pages runs `47628298287` and `47628298223` showed success only because errors were not treated as failures; they are not evidence the game launched successfully. Do not cite them as successful validation of the style comparison build.
- Next: inspect the latest combined commit's Godot CI and Pages workflow results. If they fail, read logs and repair. Only then give the user the updated playable URL. Browser-based visual verification is still not established merely by CI success.

- Follow-up code commit: `718be8ab8b22c8128501b167c294df77eb0f5550`; this ensures the corrected game source is the HEAD that triggers both strengthened workflows.
- Latest Godot CI run: `47644380091` (run #70), currently in progress when checked.
- Latest Pages run: `47644380042` (run #61), currently in progress when checked.
- Earlier runs were cancelled because rapid sequential commits superseded them. The only runs to judge are the latest runs for commit `718be8ab8b22c8128501b167c294df77eb0f5550`.
- Do not give the user a new-play URL until the latest validation and deployment complete successfully.


## 24. Second black-screen report and browser-level validation

- User provided a second screenshot showing the Pages game canvas still uniformly dark/blank after the previous "success" report. This confirms the previous repair was not sufficient. Retract the claim that the game was verified playable: the prior Godot headless checks and Pages deployment only passed their limited checks.
- The last known deployed commit at the time of the screenshot was `3f98359382f6bdb3213c32751cce0d6ebf5a01b3`; its Godot CI and Pages workflow were green, but no browser rendering check existed.
- Current source still builds the scene dynamically in `scripts/game.gd`; the main scene is a minimal Node3D with that script attached. The camera is explicitly set current in `_build_player()`. The previous `get_viewport_rect()` parse issue had already been replaced with `get_viewport().get_visible_rect()`; that fix alone did not resolve the user's observed black screen.
- Added `tests/web_visual_smoke.cjs` to start the exported web build locally in Chromium/Playwright, collect JavaScript page errors and failed WASM/PCK requests, capture the canvas, and reject a near-uniform/blank render based on sampled color variation.
- Updated `.github/workflows/deploy-pages.yml` to install Node.js, Playwright and Chromium and run the browser visual smoke test after Web export but before uploading the Pages artifact. A blank browser canvas should now fail deployment rather than be published.
- Browser test source and workflow commits: `2b8ac57b75a23e635bffa534fbfc282540134581`, `7fd2a692cbf2a00ebeec1dccf3452718cea4223c`, `e72851dcab8853b9c53a6822713f16693b400147`, `b9d7f7c5cc51b793fbde920febef85c4a9ea8b1d`, and latest matcher simplification commit `216aa421bc9f8caa274a7104bfb39b156ae4bd42`.
- Latest workflow runs for `216aa421bc9f8caa274a7104bfb39b156ae4bd42`: Godot CI `47645100311` and Pages build/deploy `47645100248`; both were still in progress at the time this state note was written. The Pages job includes the new browser visual test step.
- Do not tell the user the black-screen issue is fixed, and do not provide the Pages URL as ready to play until the new browser test passes. If it fails, inspect the browser test logs, diagnose the actual Web runtime error/rendering issue, repair and rerun. A successful browser smoke test is the minimum release gate; user screenshot remains the final confirmation.


## 25. Browser test environment failure and portable server fix

- The user shared GitHub Actions run #68 (`47645150394`) showing the browser visual validation step failed. Inspected the exact job log: Godot import, headless startup, Web export, Node setup, and Playwright dependency installation all succeeded. The browser itself did not start because the test attempted to spawn `python3`, which is absent from the `barichello/godot-ci:4.4.1` container (`Error: spawn python3 ENOENT`).
- This is a test harness/environment failure, not yet evidence of a new game runtime failure. No Pages artifact was uploaded and no deploy occurred, correctly preventing an unverified build from going live.
- Fixed `tests/web_visual_smoke.cjs` in commit `7ebb2de884195bbca0480ff9bec236e4dc5356ed`: replaced the external Python HTTP server with a Node built-in HTTP server, including explicit MIME types for HTML/JS/WASM/PCK and same-origin isolation headers. This removes the missing-Python dependency.
- New validation runs for the fix: Godot CI `47645475040`, Pages build/deploy `47645474933`, GitHub Pages `47645473922`. They were queued when this note was written.
- Next: inspect the Pages job and browser visual test output. Only if Chromium loads the game, has no page errors/failed critical assets, and the canvas shows non-uniform rendered scene detail may the build be deployed and offered for user testing. If it fails, continue from the actual browser error logs.


## 26. Browser visual test passed and Pages deployed

- Latest release commit under test: `f22f91a9840647a5fd5d6884df3d6dca50173973`.
- Godot CI run `47645496523`: completed successfully.
- Pages build/deploy run `47645496535`: completed successfully; both `build` and `deploy` jobs succeeded.
- GitHub Pages workflow run `47645496263`: completed successfully.
- Inspected the actual job log for the browser visual step. Chromium loaded the exported game at 1440x900; canvas reported 1440x900; sampled color buckets=269; mean RGB channel standard deviation=57.02; pageErrors=[]; critical WASM/PCK request failures=[]. Log explicitly reports: "Browser visual smoke test passed: rendered canvas contains scene detail."
- This is the first confirmed automated browser render of a non-blank game canvas. The current Pages build has now been deployed. It does not replace the user's own browser/device confirmation, but the test now verifies more than headless Godot startup.
- User should retry the published page with a hard refresh. If their browser still shows a blank page, capture browser/device details and inspect live-site differences (cache, browser/WebGL compatibility, console/network) rather than assuming the local CI render proves every client environment.


## 27. Return to Stage 3 — environment art sample implementation

- User supplied a visual target board showing a much more detailed industrial scrapyard than the original low-poly prototype. User explicitly asked to establish the appearance of environment, objects, people and UI by referencing competitors and using a visual sample before further development. User then approved the next action: turn the sample into production standards and implement the environment assets in the actual game.
- Collaboration route remains the established seven stages. This environment subtask is part of Stage 3 (art style); it does not reset the route or authorize skipping later stages. User's standing instruction remains: break each stage into concrete sub-items, produce multiple distinct options for each decision item, then implement the chosen direction; small experiments must not make the project lose the seven-stage sequence.
- Audited the current game code before editing. The yard floor was a flat single-color PlaneMesh; the rear workshop was mostly a low wall/sign; fence detailing had rails/posts but no complete infill; scrap piles were mostly repeated box primitives; no recognizable construction machine prop existed. The previous A/B/C switch mainly recolored the same primitive scene and therefore did not meet the user's supplied visual target.
- Added the first environment implementation in code commit `4252c0d4b1e8b4112963f480b413f11246707710`, then added three real ground-material variants in code commit `953afc83557732fec95d1111a0ff05cfbb21cd51`:
  - procedural concrete shader with broad wear, fine aggregate and localized oil staining;
  - A used industrial concrete, B cleaner/lighter concrete, C darker warmer salvage-yard surface, wired to the existing in-game A/B/C selector;
  - corrugated-steel workshop facade with loading-bay recess/shutter, service door, window, beams, fasteners and sign;
  - filled fence bays with impact plates, rails, vertical bars and diagonal braces;
  - layered scrap sheet-metal and pipe clusters;
  - static background excavator silhouette with tracks, cab, boom, bucket and hydraulic rams.
- Added `docs/ENVIRONMENT_ART_SAMPLE_01.md` in commit `d7fda701eedc3ca96883ad84d68e86ec5811f746`. It records the reference-derived environment target, implemented first pass, the three ground treatments, production rules and acceptance checklist. The assets remain procedural prototype geometry, not final photorealistic production assets. The user's visual acceptance is pending.
- The latest workflows triggered by these commits were still queued/in progress when this entry was written: code commit `953afc83557732fec95d1111a0ff05cfbb21cd51` has Godot CI `47647566297`, Pages deploy `47647566219`, Pages build `47647565855`; documentation HEAD `d7fda701eedc3ca96883ad84d68e86ec5811f746` has Godot CI `47647594959`, Pages deploy `47647594911`, Pages build `47647594119`. Check only the latest HEAD runs after this state update; earlier runs may be cancelled by subsequent pushes.
- Next: validate the latest HEAD, inspect actual errors and repair. Once Pages browser visual test passes and deployment succeeds, ask the user to review the real in-game environment. Do not claim final art acceptance from headless CI. Continue with the next Stage 3 sub-item only after the environment pass is reviewed; prepare three distinct character-art options next. Preserve all six gameplay systems and the rest of the seven-stage route.


## 28. Follow-up CI repair after environment art sample

- User shared Actions screenshot showing Godot CI #85 and Web deploy #76 failed on commit `dfcaba5`; Pages build #84 succeeded but does not validate the Godot project.
- Retrieved both failing job logs. The first duplicate-function fix was incomplete and exposed additional compile errors:
  1. `_add_fence_mesh_panels()`: GDScript could not infer the type of local `x` derived from a Variant loop variable.
  2. `_add_module_details()`: its five calls still referenced the environment helper `_add_detail_box(Vector3, Vector3, Color, ...)` rather than the new local-parent helper `_add_module_detail_box(Node3D, Vector3, Vector3, Color)`.
- Fixed both in commit `98cf19a3901c5a025b8ae3f6d56337ab9248111f`: explicitly type fence coordinate as float and redirect all five module-detail calls to the correctly typed helper.
- This is a code repair only; no art direction or gameplay scope change. Await new Godot CI, web deploy and Pages build for commit `98cf19a`. Do not announce the environment sample as ready until the latest Godot CI and web deployment succeed and browser visual verification is completed.


## 29. Browser WebGL screenshot timeout repair

- User supplied Actions screenshot for HEAD `36e948168b4db278fd5a3abd8dedec6057f9a2bb`: Godot CI #87 succeeded, Pages build #86 succeeded, but Web deploy #78 failed.
- Inspected deploy job `146078640216` logs. Godot import/startup/export all succeeded. The only failure was `tests/web_visual_smoke.cjs:75`: Playwright `locator.screenshot()` timed out waiting for the continuously repainting WebGL canvas to become visually stable.
- Repaired the browser test in commit `53ed3ab7399dcdda35f4b83fd36788012119bac8`: capture the viewport with `page.screenshot()` (which does not require a stable canvas node), then crop to the canvas bounding box with Sharp before running the existing pixel/color analysis. Added an explicit visible-canvas-bounds check.
- No gameplay or art assets changed in this repair. The latest commit must pass Godot CI, Web deploy including the browser visual test, and Pages build/deploy before asking the user to review the new environment art.


## 30. Three distinct environment geometry options — implementation underway

- User approved continuing the established seven-stage workflow after reviewing the deployed A-style environment screenshot. Current work remains Stage 3 (art style), environment sub-item; do not advance to character or UI art selection until the environment options can be compared and the user selects a direction.
- Re-read the current project state, latest main-branch commit and `scripts/game.gd`. Confirmed that the previous A/B/C selector mostly changed material colors, roughness, lighting and ground shader on the same geometry. This did not provide three genuinely different environment art samples.
- Added separate, mutually exclusive procedural environment geometry groups in code commit `9c08ddffcab395851b171d26535cf1df23bc9b7c`:
  - A: steel service canopy, structural beams/columns, industrial work lights, cable reels and pipe rack.
  - B: clean modern processing-hall facade, glazed bays, bright canopy, four color-coded recycling cells and conveyor rollers.
  - C: mismatched salvaged-sheet lean-to, uneven roof panels, irregular scrap heaps and rust drums.
- The existing A/B/C buttons now toggle these geometry roots while retaining their respective palette, lighting and ground treatment. No gameplay systems or generator economy rules were changed.
- Updated `docs/ENVIRONMENT_ART_SAMPLE_01.md` with the geometry distinction and acceptance caveat. Both code and documentation commits trigger CI/deployment; check latest HEAD runs and repair errors before offering a new playtest URL. Do not claim visual acceptance until the browser build is deployed and the user has reviewed it.



## 31. User feedback — style comparison still reads as simple primitives

- User reviewed the live A/B/C comparison and reported that the visual result still looks like the previous simple blocks. This feedback is correct: the three environment roots add different layouts, but much of the scene still uses primitive box-based construction; the four generator modules also retain box meshes as their primary forms, and the procedural character silhouettes are still placeholder geometry.
- Re-audited `scripts/game.gd` and the art/ environment sample guides. Confirmed that this is an asset-shape and production-quality gap, not a color/lighting tuning issue. Do not describe the current variants as three finished art styles or as visually accepted.
- First corrective implementation committed as `c0ac063dd95f9dc6e995687a7a5e65a00c77f8d4` (`feat: add recognizable generator component geometry`):
  - Engine module gains raised cylinder-head forms, stacked cooling fins, side cast ribs and a front hub.
  - Alternator gains a rounded cylindrical casing, end bell, shaft and copper winding bands.
  - Radiator gains a denser fin bank, top/bottom tanks and side rails.
  - Outer cover gains pressed-panel ribs and visible fasteners.
  - These details are attached to their removable module nodes so existing selection/removal logic remains intact.
- This is a focused procedural geometry improvement, not a final production model and not yet proof that the overall yard, characters and UI meet the reference board. The next art work must replace the remaining primitive-heavy hero/environment/character silhouettes with authored, coherent model assets and distinct style treatments; compare in the actual browser build before calling the result accepted.
- Godot CI run `47651361636` and Web deploy run `47651361556` were created for code commit `c0ac063`; both were in progress when this entry was added. Web deploy includes browser visual smoke test. Check latest HEAD runs after this documentation update; do not claim success until complete.



## 32. Stage 3 correction — authored mesh environment kits

- User confirmed that the previous A/B/C output was still simple blocks and not acceptable. The failure was accepted; the art task is not complete, and the project must stay in Stage 3.
- Replaced the previous primitive-only A/B/C environment option roots with three separate imported Wavefront OBJ mesh kits and matching MTL material libraries:
  - **A — Real industrial:** corrugated workshop wall, exposed steel columns and roof trusses, detailed shutter slats, safety stripe, cable spools and stacked steel stock.
  - **B — Bright modern:** glazed modular hall, segmented arched roof ribs, clean blue structural steel, four color-coded material cells and a roller conveyor.
  - **C — Rough salvage:** uneven corrugated sheet lean-to, irregular leaning supports and patched roof sheets, mixed bent scrap/pipe stock and rust drums.
- Added assets under `assets/environment/environment_{a,b,c}.obj` and matching `.mtl` files. The runtime A/B/C selector now loads and toggles the corresponding imported mesh kit. The older generic warehouse facade, extra fence infill, primitive scrap clusters and static excavator calls were removed from the common environment build to reduce duplicated primitive-heavy dressing. Shared gameplay interactions, generator module logic, economy and controls were not changed.
- Code commit: `05f14bc9dd946afbda5ae32af7c8ba32478a5931`. OBJ geometry/material assignment corrections were committed in the subsequent asset commits; check latest main HEAD and Actions, not only this intermediate code commit.
- This is a stronger environment mesh prototype, but it is **not yet a final production art pass** and must not be described as approved. Automated Godot import and browser visual validation are still required; after deployment, inspect the real game result against the reference target. The user must review the actual result before moving to character art options.
- Do not advance to generator redesign or character/UI art selection as a detour. The current art task is the three whole-yard visual directions. Once environment quality is accepted, continue Stage 3 with the three character options, then supporting objects and UI, keeping the seven-stage route intact.


## 33. Stage 3 — shared yard prop refinement after A/B/C mesh kits

- Code commit: `f9d5e843ba2831ddb487ddce620a4c43b9e07d44` (`art: replace shared yard primitives with structured salvage props`).
- Continued the whole-yard pass rather than isolating the generator: scrap heaps now combine faceted cast fragments, cut pipe sections and a wheel hub; storage containers use corner castings, corrugated ribs, door leaves and locking bars; the sorting station uses tapered receiving hoppers; the workbench has a framed structure, pegboard, hanging tools, vise and grinding wheel; yard lamps use tapered poles, arms and hoods; perimeter fencing has framed bays, wire members and diagonal bracing.
- The three imported A/B/C environment meshes remain separate and are still switched by the in-game style selector. Shared yard props are being upgraded as a common readability layer; they are not yet three independently art-directed complete yards.
- Automated validation is required for the new `PrismMesh` and updated GDScript functions. Check Godot CI and Pages/browser visual validation for this exact code commit.
- Stage 3 remains **in progress / not accepted**. The three environment directions still need actual in-game comparison, camera-distance inspection and user review. Character, generator, object and UI art remain prototype-level and are not being declared complete.
- Next environment sub-items: remove remaining oversized primitive boundary/yard blocks where they read as placeholders; inspect the A/B/C mesh placement/material visibility; ensure the shared prop layer does not flatten the visual differences among A/B/C. Then prepare the three differentiated character appearance options as required by the seven-stage option-first workflow.


- Follow-up code commit: `e40cc0076b6538082c2875775ff32ce2473b5e74` removes the oversized visible primitive boundary walls and rear sign backing that competed with/obscured the authored A/B/C building silhouettes. Invisible collision boundaries preserve the playable yard limits; the yard title is moved above the authored facade. This is a composition correction, not visual acceptance.


## 34. Latest Stage 3 work — per-style foreground yard treatment and validation

- Latest verified code base before this pass: `d34e0ddfacfa4da187cabc2daded7030da6db9d0`.
- Godot CI run `47654365092` completed successfully: project import/parse and brief headless startup passed.
- Pages run `47654365083` completed successfully: Web export, real-browser visual smoke test and GitHub Pages deployment all passed.
- Continued Stage 3 by extending the A/B/C scene roots into the foreground work area:
  - A: recessed steel service trench with grate bars and pipe cradles.
  - B: clean process/pedestrian lane markings with modular raised zone curbs.
  - C: fractured reclaimed ground slabs and rough tire-rut forms.
- These are additional low-poly prototype meshes, not final production assets and not yet visually accepted by the user.
- Shared yard props remain common. Next inspect the perimeter fence, container/barrel/pallet group and workbench/sorting area; decide which fixtures should be independently art-directed per style while preserving functional readability.
- Stage 3 remains in progress. Do not advance to character/UI selection until the user reviews and accepts the A/B/C yard comparison.


## 35. Stage 3 — independently built yard facilities per visual direction

- Code commit: `d11ed1be51a6a3f518a0be2b5e9b28b59d44f4ed`.
- The previous common storage containers, barrels, pallet stack, perimeter fence, sorting station, workbench and yard lamps have been removed from the shared environment build. Each A/B/C style root now constructs its own facility arrangement instead of inheriting one generic set of props.
- A — industrial: framed steel logistics bay with corrugated infill, heavy fabrication bench and tool rail, steel receiving skips, mast lights and braced welded perimeter.
- B — modern: modular rack bays, color-coded processing cells, bright inspection island with overhead frame, clean material hoppers, powder-coated perimeter and compact LED area lights.
- C — salvage: patched lean-to, mismatched timber sorting crates, reclaimed sleeper workbench, irregular rusty drums, leaning improvised perimeter and bare work lamps.
- These layouts are low-poly authored prototype geometry. They are materially different in silhouette, arrangement and construction language, but remain subject to visual inspection and iteration; no user acceptance is implied.
- Previous CI on commit `f1c3bfa`: Godot CI passed; Pages build was still running at last check (script import and startup smoke test passed; export/browser validation not yet complete).
- New code commit `d11ed1b` requires its own Godot CI and Pages/browser validation. Stage 3 remains in progress; user review of the actual in-game A/B/C comparison is required before moving to character, supporting object or UI art selection.


## 36. Stage 3 — style-specific salvage piles

- Code commit: `56a0120b64eb9ca5627c35d0087c19fe244ee86c`.
- Removed the three generic shared scrap-pile calls from the base yard. Each A/B/C style root now creates its own salvage cluster in the foreground:
  - A: straight-cut steel offcuts stacked in an orderly heavy-stock arrangement.
  - B: cleanly separated color-coded material bundles on a receiving pallet.
  - C: irregular crushed sheet fragments and bent reclaimed pipe.
- This changes object silhouette, grouping and material handling language rather than recoloring the same pile. Existing six-function gameplay loop and machine interaction areas are unchanged.
- The preceding code commit `d11ed1b` passed Godot CI (run `47655155546`). Its Pages workflow was cancelled by a newer push after import/startup and export-template installation; browser validation and artifact upload did not complete. The new commit requires fresh Godot and Pages checks.
- Stage 3 remains unaccepted pending user review of actual in-game A/B/C presentation.


## 37. Stage 3 — independent ground and apron language

- Code commit: `9764a966b023d974a3702e31b33d43753baafca5`.
- Removed the last shared yellow floor-edge markings and generic central grey pad. Each A/B/C style root now authors its own apron treatment:
  - A: heavy steel deck plates, visible plate joints/fasteners and restrained hazard striping.
  - B: light process apron with blue aisle borders and white pedestrian crossing marks.
  - C: mismatched reclaimed plates, oil stains and timber runners.
- The ground collision remains shared and unchanged; these are visual-only meshes so player movement and gameplay boundaries remain stable.
- Godot CI for the preceding code commit `56a0120` passed (run `47655324874`). Pages run `47655325021` was still exporting at last check; browser verification and artifact upload were not yet confirmed. This new code commit needs fresh CI and Pages validation.
- Stage 3 remains in progress and awaits user review of the actual A/B/C in-game comparison.


## 2026-12-06 — Stage 3 lighting placement correction

- Code commit `6e520923542146a4885ae2f755ca7a1a05209ac3` corrects the three environment lighting rigs:
  - A pendant suspension cylinders are vertical and terminate below the roof truss; warm diffuser faces now emit visible light.
  - B linear LED bars are lowered below the roofline and use cool emissive material.
  - C work-lamp posts now reach from the ground to below the patched shed roofline; amber diffusers are emissive.
- The preceding `7cab8d3` commit passed Godot CI and the full Pages workflow including browser smoke test and deployment. The new lighting correction still requires its own validation.
- Stage 3 remains in progress. A/B/C environment kits are low-poly authored prototypes awaiting owner visual review; no final style has been accepted.


## 39. Stage 3 — switch from code-built placeholder meshes to an asset-led 3D workflow

- The user approved changing the 3D production approach because the code-generated primitive/low-poly environment has repeatedly failed to meet the requested visual quality.
- **Production rule from this point:** do not treat GDScript-generated boxes/cylinders or the current OBJ kits as final art. Keep them only as temporary blockout/functional placeholders until replaced or deliberately retained after visual acceptance.
- **New asset workflow:** (1) research comparable game screenshots and source quality targets; (2) select commercially usable real 3D assets with explicit license evidence; (3) inspect/edit/scale/assemble them in Blender where needed; (4) import GLB/glTF into Godot with materials and collision handled separately; (5) inspect the actual game camera and browser build; (6) optimize geometry/materials and record asset provenance/license; (7) ask the user to review only a complete playable comparison, not every intermediate operation.
- Initial candidate building assets identified for evaluation (not yet downloaded, integrated, or accepted):
  - A / industrial: tevy “Steel Warehouse”, pinned v2 GLB, 25,130 triangles, three LODs, CC0 1.0. https://tevy.dev/models/warehouse/v2/lod0.glb
  - B / bright modern: tevy “Factory Hall”, pinned v1 GLB, 58,580 triangles, three LODs, open production hall with bridge crane, CC0 1.0. https://tevy.dev/models/factory-hall/v1/lod0.glb
  - C / rough salvage: tevy “Abandoned Warehouse Interior”, pinned v2 GLB, 24,778 triangles, three LODs, damaged roof/trusses and debris, CC0 1.0. https://tevy.dev/models/abandoned-warehouse/v2/lod0.glb
- These are candidate foundations, not a promise that the downloaded assets will fit the yard unchanged. Validate scale, camera composition, WebGL performance, materials, UVs, import behavior and whether the models can be adapted without losing their distinct construction language. Keep source URLs and CC0 license records in an asset manifest.
- First production target: one complete A/B/C environment comparison using actual imported building assets plus a coherent supporting yard kit. Do not add more procedural decoration to disguise weak silhouettes. Do not move to character/UI art until the environment comparison is ready for owner review.
- Current code HEAD at this audit: a12a494e5eb567ede565584c908cda72974a2144. Its Godot CI and Pages workflow both completed successfully; this is pipeline validation only, not art acceptance or proof of visual quality.
- Stage 3 remains in progress and unaccepted.


## 40. Stage 3 — first licensed GLB building integration

- Integrated a first asset-led environment path in `scripts/game.gd`: each A/B/C variant now attempts to instantiate a complete imported GLB scene as its primary building silhouette; the prior OBJ mesh is retained only as a fallback when the external asset is absent.
- Added pinned, CC0 1.0 source downloads to both Godot CI and Pages workflows. Assets are fetched before Godot import so they are available to the project build without relying on a local untracked copy.
- A: Steel Warehouse v2 (25,130 triangles; scale 0.30); B: Factory Hall v1 (58,580 triangles; scale 0.25); C: Abandoned Warehouse Interior v2 (24,778 triangles; scale 0.32). These initial scale/position values are provisional and require inspection in the real camera; do not call the scene visually accepted.
- The asset download script verifies that each file exists and is non-empty. Browser visual smoke testing and actual in-game camera inspection remain necessary. If any asset fails to import or causes an unsuitable composition/performance result, fix or replace it before asking for review.
- Stage 3 remains in progress. The new GLB path is a first integration experiment, not final art.


## 41. Asset download CI repair

- First GLB integration CI exposed that the `barichello/godot-ci:4.4.1` container has `wget` but not `curl`. The asset fetch script now uses the already available `wget` command with retries.
- No gameplay or art direction changed in this repair. The failed runs stopped before model download/import; rerun both pipelines before judging GLB import or visual composition.


## 2026-12-06 — GLB compatibility conversion for Godot 4.4.1

- The first pinned-asset CI run confirmed that all three source downloads succeeded, but Godot 4.4.1 rejected the source files' required `EXT_meshopt_compression` and `KHR_mesh_quantization` extensions. The earlier wget repair fixed transport only; it did not complete model integration.
- Added a Node.js 20 preprocessing step using glTF Transform. It decodes Meshopt geometry, dequantizes vertex attributes, removes the Meshopt extension marker after decoding, and writes Godot-compatible GLB files before Godot import.
- Both Godot CI and Pages now set up Node.js before fetching/converting the three pinned CC0 models. The conversion fails closed if any unconverted required glTF extension remains.
- This is an import-compatibility fix, not a visual acceptance claim. Next verify the three models import without errors, run the actual browser build, and inspect the three in-game environment variants.
- Stage 3 remains in progress and unaccepted.


- CI correction: the npm registry does not publish the guessed `meshoptimizer@1.4.0` version. The preprocessing dependency is now installed from the current published `meshoptimizer` release rather than using that invalid version pin. The glTF Transform packages remain pinned to 4.2.1.


## 2026-12-06 — faster validation and in-game environment review capture

- The containerized Godot 4.4.1 jobs repeatedly spent time initializing the 2.46 GB image. Both workflows now install the official Godot 4.4.1 Linux binary directly on the GitHub-hosted Ubuntu runner, keeping the same engine version and headless validation commands while avoiding the large container pull.
- The Pages browser smoke test now captures three screenshots by selecting the in-game A/B/C art buttons and publishes a small comparison gallery at `/visual-review/` alongside the playable build. This is intended to make the real game camera and style differences directly inspectable.
- The screenshot coordinate automation itself must be verified in the browser run; do not assume the clicks or visual comparison passed until the workflow reports success and the resulting images have been checked.
- Stage 3 remains in progress and unaccepted.


- Converter follow-up: glTF Transform's `KHRONOS_EXTENSIONS` preset does not include the vendor `EXT_meshopt_compression` extension. The importer now registers `EXTMeshoptCompression` explicitly alongside the Khronos extension set; the next CI run verifies that the decoder is actually invoked.


- The next import check identified a second source-format incompatibility: the tevy GLBs also require `KHR_texture_basisu` (KTX2/Basis textures). The pipeline now performs two explicit compatibility passes: Meshopt decode + vertex dequantization, followed by glTF Transform's KTX2-to-PNG conversion using Khronos KTX-Software 4.4.2. Godot receives standard glTF geometry and PNG textures; the original pinned CC0 source files remain untouched.
- Both conversions must pass before the assets are considered imported. The final output still needs Godot import, runtime and browser camera validation.


- Godot 4.4.1 headless GLTF import emits a known editor-preview error `ERROR: Parameter "t" is null.` from the dummy renderer when generating scene thumbnails; this is documented in Godot issue #108994 and is not an asset parse failure. CI now filters only that exact known message while continuing to fail on all other script, parse and engine errors. The imported GLBs are still tested by runtime startup and Web export.


- Browser review correction: the first screenshot automation clicked slightly above the style-button row, so all three saved screenshots showed style A despite the browser smoke test passing. The click targets are now moved into the measured button row, and the test compares A/B/C screenshot pixels and fails if the variants are not visibly distinct. Do not present the earlier gallery as a valid comparison; replace it only after this check passes.


- In-game A/B/C browser capture is now verified: the screenshot test records large visual differences (A↔B mean pixel difference 51.459; A↔C 27.705 on normalized thumbnails). The B factory read too close to clipped white because of combined sun/ambient energy and bright material values. Its directional light, ambient fill, cool concrete albedo and material-value lift have been reduced to retain a bright modern facility while restoring surface detail and contrast. Re-run browser captures before showing this lighting adjustment as final.
