# SCRAP EMPIRE — Competitor Study 01
## Reference games: art direction, camera, UI, interaction and production lessons

Research date: 2026-12-06
Project baseline: read `docs/PROJECT_STATE.md` first.
Purpose: inform presentation and production decisions. This study does **not** replace or redesign the approved six-system gameplay.

---

## 1. Executive conclusion

SCRAP EMPIRE should not become a generic junkyard collection game or a factory conveyor-belt game. Its strongest identity is:

**Mechanical appraisal + meaningful whole-machine/repair/dismantle decisions + satisfying layered dismantling + independent used-part/material economy + business growth.**

Use the three references selectively:
- **Junkyard Simulator**: scrapyard atmosphere, heavy machinery, repair workshop, vehicle handling, readable machine interaction and contextual tutorials.
- **Recycling Center Simulator**: clear material categorization, factory workflow, sorting/production visual language, storage and business expansion.
- **Ship Graveyard Simulator 2**: large modular objects, visible dismantling progress, tool identity, salvage objectives, hazards and the satisfying removal of large structural sections.

Do not copy their gameplay loops wholesale. The established SCRAP EMPIRE loop remains authoritative.

## 2. Reference A — Junkyard Simulator

Official Steam page: https://store.steampowered.com/app/671970/Junkyard_Simulator/
Steam community updates: https://steamcommunity.com/app/671970/allnews/

### Observations
- Its product identity is broad scrapyard work: heavy machinery, processing scrap into raw materials, finding and restoring vehicles/furniture/parts, towing and compressing vehicles, selling finds through a market, and exploring the yard.
- Visual language emphasizes a lived-in, weathered junkyard: rusted vehicles, heavy equipment, cluttered work areas and machinery that looks used rather than showroom-new.
- Screenshots show contextual interaction prompts and outlined/selected mechanical targets. This helps communicate what can be acted on.
- The game has repeatedly improved machine controls, keybinding explanations, one-time tutorials, directional icons and UI visibility in response to usability feedback. This is a strong lesson: complex machinery needs clear affordances and onboarding.
- Its scope is broad, but breadth can dilute focus if every activity competes for development time.

### Borrow/adapt
- Layered environmental storytelling: stacked parts, old tires, pallets, containers, tool stations, work lights and visible work zones.
- Strong material wear: chipped paint, rust at seams, oil stains, scratched metal, faded labels, grease and dirt variation.
- Clear target highlight, short interaction prompts and contextual machine tutorials.
- Distinct silhouettes and readable operating areas for equipment.

### Avoid
- Expanding too early into unrelated scavenging, vehicles, collectibles and side activities.
- Cluttering the yard so much that the main machine and its interactable modules become hard to read.

## 3. Reference B — Recycling Center Simulator

Official Steam page: https://store.steampowered.com/app/2928520/Recycling_Center_Simulator/

### Observations
- Its published loop is bargaining for raw waste, collecting it, sorting it, processing it into more valuable products, selling products and expanding the factory.
- The first-person presentation puts the player inside the production floor. Screenshots emphasize conveyors, processing machines, pallets and color-coded material streams.
- Material color coding and visible destination bins make a multi-category workflow legible at a glance.
- A review describes conveyor sorting with colored categories, matching bins, combo bonuses, downstream processing and storage/sales. Another review criticizes sorting hitboxes and repetitive grind. These are useful opposing lessons: a sorting activity must feel accurate, quick and rewarding, not fiddly.

### Borrow/adapt
- Stable material color language and clear labels/icons for steel, copper, aluminium and mixed/contaminated scrap.
- A visible path from input -> sorting -> processing -> storage -> sale.
- Pallet/storage presentation that communicates volume and stock.
- Factory expansion that visually demonstrates progress.

### Avoid
- Requiring excessive manual handling of every small piece.
- Tiny hitboxes, unclear bin targets or accidental mis-sorting.
- Repetitive sorting with no decisions or economic consequence.

### SCRAP EMPIRE adaptation
Material sorting should be a meaningful downstream consequence of the dismantling decision, not an isolated arcade chore. Sorting quality/categories should influence revenue and be readable in the inventory/ledger. The MVP can begin with a compact station and a small number of categories.

## 4. Reference C — Ship Graveyard Simulator 2

Official Steam page: https://store.steampowered.com/app/2201940/Ship_Graveyard_Simulator_2/

### Observations
- The game centers on dismantling large shipwrecks into smaller pieces and recovering valuable materials.
- Official descriptions identify modular wreck components such as engines, pumps and control panels; large fragments use cranes/containers.
- It uses multiple tools (e.g. hammer, saw, torch) and different material/structure requirements. Reviews describe contracts and material targets, upgrades and recycling.
- Its large ship silhouettes and industrial coastal environment communicate scale and labor.
- Reviews praise the satisfaction of dismantling large structures and progression through tool upgrades, but also note that repetitive hold/click actions can become boring if dismantling lacks variation.

### Borrow/adapt
- A machine should have a readable hierarchy: outer shell -> major modules -> internal components -> recoverable material.
- Removal should visibly change the silhouette and reveal what was underneath.
- Each tool should have a clear purpose and satisfying sound/visual feedback.
- Show progress in meaningful chunks, not only a percentage bar.
- Give the player a reason to target particular modules (condition, value, contract/market demand).

### Avoid
- Repetitive interaction that is mechanically identical for every part.
- Giant scale before the basic machine dismantling is satisfying.
- Treating all recovered output as undifferentiated raw metal.

## 5. Cross-reference comparison

| Dimension | Junkyard Simulator | Recycling Center Simulator | Ship Graveyard Simulator 2 | SCRAP EMPIRE direction |
|---|---|---|---|---|
| Environment | Broad, cluttered scrapyard | Organized factory floor | Huge coastal ship graveyard | Compact, readable industrial scrapyard |
| Main visual hook | Vehicles and heavy equipment | Sorting/production line | Large dismantlable wrecks | Detailed machines with removable modules |
| Camera | First-person-focused interaction in key work | First-person factory immersion | First-person dismantling | Existing third-person prototype; evaluate orbit distance/visibility before locking |
| Interaction | Machinery controls, prompts, tutorials | Handling, sorting and machines | Tool-based dismantling | Contextual module interaction + strategic sequence |
| UI lesson | Key prompts and tutorials matter | Color coding and production status matter | Objectives/material targets and inventory matter | Minimal HUD + detailed inspection/part panel + clear sale/profit feedback |
| Progression | Equipment, restoration, market and yard activities | Factory expansion and production | Tool upgrades, contracts and larger ships | Tool/equipment upgrades tied to appraisal, integrity and profit |
| Risk | Activity sprawl | Repetitive sorting/grind | Repetitive dismantling | Preserve focus; make each action alter value or options |

## 6. Proposed visual benchmark for SCRAP EMPIRE (proposal, not final lock)

These are production recommendations derived from the comparison and the existing prototype. They are not yet a final approved art bible.

### 6.1 Overall art direction
- Stylized realism: believable proportions and mechanical construction, with simplified/readable forms.
- Cleaner and more legible than a photorealistic junkyard; more material richness and industrial character than a toy-like low-poly look.
- Use controlled weathering, not uniform dirt everywhere.
- Prioritize silhouette, material separation and interaction readability over tiny details.
- Main palette proposal: warm rust/orange accents, muted steel/charcoal, aged concrete, safety yellow, restrained industrial blue/green. Reserve bright colors for interactive/important objects.

### 6.2 Machine design
- Every machine needs a clear outer silhouette and a hierarchy of removable modules.
- Important parts should have distinct shapes/materials and visible attachment logic.
- Internal details should be revealed progressively as modules are removed.
- Inspection should communicate condition through a combination of label, condition grade, visual wear and highlighted component.
- The diesel generator remains the first benchmark asset; do not create a broad machine catalogue before it meets the standard.

### 6.3 Character design
- Keep the three already-established roles distinct:
  - Player / scrapyard owner: practical workwear, readable silhouette, neutral base colors.
  - Dismantling technician: tool-oriented, protective equipment, more technical visual identity.
  - Warehouse manager: inventory/scanner/clipboard identity, organized silhouette.
- Current procedural models are placeholders/prototypes, not final assets.
- Use a consistent body proportion, material roughness and detail density across all three.

### 6.4 Yard design
- Organize the yard into readable functional zones: machine inspection/dismantling, sorting/recovery, storage/loading, office/trading.
- Use props to tell the story of work, but keep pathways and the current objective visually clear.
- Reuse a consistent modular kit: fences, containers, pallets, barrels, safety bollards, work lights, signs and floor markings.
- Lighting should keep the machine readable and avoid losing dark mechanical details in shadow.

### 6.5 Camera and interaction
- Do not switch to first person merely because the references use it. The existing third-person camera is a current prototype decision, not a final lock.
- The deciding test is whether the player can see the target module, understand the interaction prompt, judge the machine's overall state and enjoy the removal animation without camera obstruction.
- Prototype a close inspection mode or controlled camera focus for machine details if the orbit camera cannot show internal layers clearly.
- Keep movement and camera controls consistent; when an interaction panel opens, cursor/input focus must be predictable.
- Highlight only the current target and communicate why it is selectable.

### 6.6 UI
- In-world: restrained prompts, interaction icon, selected-part highlight.
- Inspection panel: part name, condition/health, hidden value discovery, estimated used-part value and material recovery estimate.
- Disposition panel: compare whole-machine sale, repair/refurbish and dismantle value once all three branches are implemented.
- Inventory: separate used parts from raw materials.
- Ledger: acquisition cost, sales revenue, costs, realized profit and recent transactions.
- Use category colors consistently but never rely on color alone; pair with icons/text.
- Keep the main HUD compact; put detail in contextual panels.

## 7. Concrete production standards / acceptance checks

Before broad content production, the generator benchmark should pass:
1. Its overall silhouette reads clearly at normal gameplay camera distance.
2. Four major modules can be visually distinguished without relying only on labels.
3. Material differences (painted steel, rust, copper, aluminium, rubber, plastic) are recognizable.
4. Removing a module reveals a meaningful new layer or cavity.
5. Selected module highlight is clear but does not obscure its material.
6. Inspection information is understandable within a few seconds.
7. Dismantling has anticipation, tool contact, detachment, landing/collection and confirmation feedback.
8. UI does not cover the machine's important interaction area.
9. The yard has clear functional zones and readable navigation.
10. Character silhouettes/roles remain distinct at gameplay camera distance.

## 8. Development implications — next tasks

1. Do not change the six-system gameplay baseline.
2. Use the current diesel generator, player, technician, warehouse manager and yard as the art benchmark set.
3. Create a reference board / art bible before creating more machines.
4. Review the existing prototype camera and UI against the benchmark; make targeted changes rather than a blind camera rewrite.
5. Then implement the next missing gameplay branch in dependency order: acquisition/auction and disposition decision, followed by repair/refurbishment. Do not expand the machine catalogue first.

## 9. Sources

- Junkyard Simulator Steam: https://store.steampowered.com/app/671970/Junkyard_Simulator/
- Junkyard Simulator official community updates (controls, tutorials, UI): https://steamcommunity.com/app/671970/allnews/
- Recycling Center Simulator Steam: https://store.steampowered.com/app/2928520/Recycling_Center_Simulator/
- Recycling Center Simulator review / sorting and production flow: https://moviesgamesandtech.com/2025/09/04/review-recycling-center-simulator/
- Recycling Center Simulator player review discussing sorting hitboxes and grind: https://store.steampowered.com/app/2928520/Recycling_Center_Simulator/?curator_clanid=45226960
- Ship Graveyard Simulator 2 Steam: https://store.steampowered.com/app/2201940/Ship_Graveyard_Simulator_2/
- Ship Graveyard Simulator 2 review / tool and camera observations: https://gertlushgaming.co.uk/ship-graveyard-simulator-2-review-is-dismantling-ships-as-fun-as-it-sounds/
- Ship Graveyard Simulator 2 review / progression and dismantling feedback: https://roundtablecoop.com/reviews/ship-graveyard-simulator-2-review-solid-and-polished/


## 10. First-machine onboarding research — compact electric motor

Research date: 2026-12-06. This section extends competitor research for the selected first-machine direction; it does not alter the six-system gameplay.

### 10.1 What the references actually demonstrate

- **Ship Graveyard Simulator 2:** a top-rated player review describes the first job as a small free ship section that functions as a tutorial, teaching tools step by step; a separate review also describes the first dismantling target as a small section before progressively larger ships. This supports a small first workpiece and staged complexity, not the claim that every first task must be a particular machine. Sources: Steam review `https://steamcommunity.com/app/2201940/reviews/?browsefilter=toprated`; XboxAddict review `https://old.xboxaddict.com/Staff-Review/14992/Ship-Graveyard-Simulator-2.html`.
- **Recycling Center Simulator:** a gameplay walkthrough shows the opening sequence installing the first paper shredder, negotiating for scrap, collecting waste, manually sorting, processing paper and selling the first output; later it adds another machine and a worker. This supports teaching one production path before adding equipment. Source: `https://www.youtube.com/watch?v=b5GSxoOfUGQ` (chapters in video description).
- **Junkyard Simulator:** its official update explicitly adds one-time tutorials when players first approach the market, vehicle lift and parcel packer, alongside clearer controls and keybinding descriptions. Later updates describe a rebuilt tutorial. This supports contextual, just-in-time machine instruction. Sources: `https://steamcommunity.com/app/671970/allnews/` and `https://store.steampowered.com/news/posts/?appgroupname=Junkyard+Simulator&appids=671970&enddate=1771086009&feed=steam_community_announcements`.

### 10.2 Why a small electric motor is a good first machine (design inference)

A compact induction motor has a compact, recognizable silhouette and a limited set of major assemblies. Technical references identify the terminal/conduit box, end bells/end shields, housing/frame, stator core and windings, rotor, shaft, bearings and cooling fan. A motor-rewinding guide describes a basic disassembly sequence of documenting configuration, removing end bells, removing rotor, then bearings. Sources: `https://pspowers.com/wp-content/uploads/2021/05/Motor-Control-Fundamentals-PDFDrive-.pdf#page=20`; `https://www.imeep-eg.org/wp-content/uploads/2022/09/Motor-Rewinding-Guideline-Final_20220815-.pdf#page=15`.

For the game, simplify this real assembly into four readable, recoverable gameplay groups; do not simulate every bolt or bearing:
1. Terminal box / external electrical cover — small steel or plastic housing; easy first interaction.
2. End cover and cooling fan — one visible assembly; reveals the rotor end.
3. Rotor and shaft — reusable metal assembly if condition is good.
4. Stator and copper windings — valuable used-part or destructive copper recovery outcome.

The outer motor frame/housing remains the structural shell and can be valued separately as steel/iron after the inner assemblies are removed. Do not promise that every stator winding is reusable; inspection condition should govern used-part versus material value.

### 10.3 First-machine scope guardrails

- One compact, bench/floor-mounted induction motor; no attached pump, gearbox or belt-driven machine in the tutorial version.
- 3–4 meaningful interactions, not screw-by-screw teardown.
- Teach inspection first, then a simple safe/efficient removal order; allow the player to choose a more valuable but riskier action later as the six systems mature.
- Every removed group should visibly expose the next layer and have distinct used-part/material outcomes.
- Keep the same core economic decision (whole-machine sale / repair later / dismantle) even if the tutorial initially guides the player through a limited route.
- The later diesel generator remains a higher-complexity machine and is not discarded.

### 10.4 Three visual directions prepared for selection

- **A — Enclosed industrial motor:** compact blue cast-iron finned housing, end cover, shaft, terminal box. Most legible and production-efficient; internals are revealed progressively.
- **B — Open-frame salvage motor:** exposed frame and visible copper stator/rotor from the start. Strongest mechanical appeal, but less suitable for a first appraisal because it reveals too much before the player acts.
- **C — Reconditioned workshop motor:** silver-grey body with yellow safety guard and dark end cap, mixed new/old repair clues. Balanced commercial look; communicates a machine that has been repaired before.

These are concept options, not an approved final design. The generated comparison board is a concept reference only, not a game asset or evidence of implementation. Wait for the user's choice/mix before locking the appearance and implementing the selected version.
