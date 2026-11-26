# 07 — Experience

**Status:** Aligned with completed Vertical Slice (v0.2)
**Version:** 0.2
**Depends on:** `00-vision.md`, `01-core-loop.md`, `03-mining-and-construction.md`
**Feeds into:** `08-content-plan.md`, `09-technology.md`, `10-production.md`

---

## 1. Experience principles

1. **The world is the interface.** Prefer in-world panels, holograms, and physical gauges over modal menus.
2. **One grammar everywhere.** Interact, build, scan, and inspect use consistent input and visual language.
3. **Instrument, don't hide.** Every important state has a gauge, overlay, or audio cue.
4. **Respect the player's time.** Blueprints, remote management, time acceleration, and save-anywhere.
5. **Readable at a glance.** A player should understand a room, a machine, and a route in under 3 seconds.
6. **Diegetic first, convenient second.** The wrist terminal exists, but the machine panel is on the machine.
7. **No surprise failure.** Warnings precede consequences; recovery is possible.
8. **Co-op is a first-class experience.** Shared UI, permissions, pings, and roles from day one.

---

## 2. Controls

### 2.1 Keyboard and mouse (default — aligned with vertical slice)
| Action | Key |
|---|---|
| Move (local tangent plane) | WASD |
| Jetpack Out (radial `+up`) | Space (hold) |
| Jetpack In (radial `-up`) | Ctrl (hold) |
| Sprint | Shift |
| Machine Interact (deposit / collect) | E |
| Primary tool / Timed drill / Place machine | Hold LMB |
| Secondary / Cancel build mode / Cut mode | RMB |
| Sub-surface Scanner Pulse | Hold Q |
| Place Demolition Charge | G |
| Remote Detonate Charges | H |
| Assay Terminal (trade / upgrades / charter) | T |
| Suit Cargo Manifest (inspect / jettison rock) | I (or Tab) |
| Build Mode Toggle | B |
| Select Machine (in Build Mode) | 1–9 and 0 |
| Build Page | Tab |
| Claim Board / Travel | M |
| Co-op Session Panel | C |
| Rotate Hologram | R |
| Dismantle Aimed Machine (50% refund) | X |
| Nudge / Flashlight | Arrow keys / L |
| Quick Save / Quick Load | F5 / F9 |
| Contracts / Codex | J / K |
| Ping / Push-to-talk | Middle mouse / V |
| Close UI / Pause / Free Mouse | Esc |

### 2.2 Controller
- Full parity: movement, look, interact, tool wheel, build, scan, map, inventory.
- Radial menus for tools and build categories.
- Context-sensitive prompts; no keyboard-only actions.
- Steam Deck: verified; default layout; readable at 1280×800; 40–60 fps target.

### 2.3 Remapping and input modes
- Every action remappable; multiple bindings; conflict detection.
- Toggle vs. hold for sprint, crouch, scan, build, jetpack.
- Sensitivity, deadzone, inversion, acceleration; separate scoped/ADS sensitivity.
- Accessibility input: one-handed layouts, sticky keys, hold-to-toggle, auto-walk, aim assist (optional).

---

## 3. HUD

### 3.1 Default layout (proven in vertical slice)
```
┌──────────────────────────────────────────────────────────────────────┐
│ [StatsPanel: Mass / MassBar / Spin / Removed] [Tutorial / Objective] │
│ [Cargo: 46/200 u · 222 cr · [I] inventory   ]                        │
│ [Charges: 2  Drill Mk 1 (3.5 m) · Credits   ]                        │
│ [Scan ● iron 16.4% ice 10.4% basalt 54.4%...]                        │
│ [Charter: deliver 2/6 steel beams           ]                        │
│                                                                      │
│                       [MassFlash: -263 t · spin +0.34%]              │
│                              [Crosshair: + / ◉]                      │
│                              [DrillBar: 0–100%]                      │
│                                                                      │
│                   [InteractPanel: [E] Deposit / BUILD...]            │
│       [HintPanel: LMB drill · Q scan · E machine · T terminal...]    │
└──────────────────────────────────────────────────────────────────────┘
```

- **StatsPanel (top-left):**
  - **Mass & MassBar:** live asteroid mass in tonnes (`Mass: 61013 t`) with visual depletion bar.
  - **Spin & Removed:** current spin rate and percentage delta vs. start (`Spin: 0.5017 rpm (+0.3% vs start)`), plus cumulative removed mass (`Removed: 263.0 t (0.43%)`).
  - **Compact Cargo Summary:** never spams a long raw item list on the side HUD; instead displays `Cargo: 46/200 u  ·  222 cr  ·  [I] inventory` (appending `FULL` at capacity).
  - **Tool & Capital:** `Charges: 2   Drill Mk 1 (3.5 m)` and `Credits: 60`.
  - **Live Scanner Readout:** `Scan ●  iron 16.4%  ice 10.4%  basalt 54.4%  regolith 18.9%` (indicator fills `●` when `Q` pulse is active; percentages update in `O(1)` on every voxel edit).
  - **Charter Tracker:** `Charter: deliver 2/6 steel beams` in amber, turning emerald green (`Charter: COMPLETE  ·  +400 cr paid`) upon completion.
- **TutorialPanel (top-center):** 8-step state-driven objective banner (`1. Hold Q to scan...` → `CHARTER COMPLETE. Expand the factory...`).
- **Center ReticleCluster:**
  - **MassFlash:** transient high-contrast popup (`-263 t (0.43%)  spin +0.34%  11 ms` or `Sold 3 iron ingot (+15 cr)`), fading over `1.2 s`.
  - **Crosshair:** subtle white `+` in open space; locks to a crimson `◉` when a voxel is within raycast range.
  - **DrillBar:** compact progress bar directly under the crosshair, visible only while actively drilling a voxel (`drill_progress > 0.001`).
- **InteractPanel (lower-center):** contextual action banner:
  - Near machine with matching cargo: `[E]  Deposit 18 iron ore, 7 ice into Furnace` (green).
  - Near machine with finished output: `[E]  Collect 8 from Fabricator` (gold).
  - Near idle machine: `Furnace  ·  idle  ·  E to interact`.
  - Near Assay Terminal: `[T]  Trade / upgrade  ·  60 cr  ·  contract ready` (cyan).
  - In Build Mode: `BUILD FABRICATOR (90 cr)  ·  1-6 select  ·  LMB place  ·  R rotate  ·  60 cr  ·  need 30 more cr` (green when affordable, amber when short on credits).
- **Modal UI discipline:** When the **Suit Cargo Manifest (`I`)** or **Assay Terminal (`T`)** is open, the crosshair and `InteractPanel` automatically hide, player movement/jetpack/drilling/scanning pause, world action keys (`E`/`G`/`H`/`B`/`X`) are blocked, and `Esc` closes the active modal before toggling mouse capture.
- **Colorblind modes:** deuteranopia/protanopia/tritanopia palettes; icons + text, not color alone.

### 3.2 Reticle states
| State | Visual | Action |
|---|---|---|
| Open / Out of range | Translucent white `+` | Look / navigate |
| Target Lock / Mine | Crimson `◉` + hardness-timed `DrillBar` | Hold LMB drill / G place charge |
| Build (Valid & Affordable) | Emerald green 3D hologram (+ flow arrow on belts) | LMB place |
| Build (Valid, Unaffordable) | Amber 3D hologram + `need N more cr` prompt | Earn credits first |
| Build (Blocked) | Crimson 3D hologram | Move to clear surface |
| Scan Active | Filled `Scan ●` badge + 30 m sub-surface emissive wave | Hold Q |
| Modal Open (`I` / `T`) | Crosshair hidden; OS/UI cursor visible | Click slots / SpinBox / buttons |

---

## 4. Key screens and flows

### 4.1 Build mode (`B`)
- **Entry:** `B`; **Tab** cycles build pages; keys `1–9`/`0` select within the page. Page 1: furnace, rig, belt, storage, generator, fabricator, crusher, arc furnace, assembler, sinter press. Page 2: Wire Mill 70 cr, Circuit Assembler 110 cr, Control Assembler 160 cr. Radial categories later.
- **Hologram:** dynamically resizes to the selected machine's exact bounding box (`2×2×2`, `1×1×1`, `0.6×0.2×4.0` belt, `2×1.6×2` fabricator), aligns its local `+Y` to the targeted voxel face normal (`_surface_basis`), and renders a forward cone arrow (`Arrow`) when placing belts.
- **Automatic foundation plinths:** On sloped or stepped voxel terrain, placement scans all columns in the machine's footprint and extrudes a concrete foundation plinth down to `min_top + 1` so machines never float.
- **Controls:** rotate (`R`), place (`LMB`), cancel (`RMB`/`B`), dismantle aimed machine for 50% refund (`X`), nudge (arrows), zoop (drag), undo (`Ctrl+Z`).
- **Three-state validity:** **Green** = valid geometry & affordable; **Amber** = valid geometry, insufficient credits/materials; **Red** = blocked geometry.

### 4.2 Scanner (`Hold Q`)
- **Passive:** faint permanent `0.12×` emissive mineral tint on exposed and near-surface ore vertices in `asteroid.gdshader` so veins are readable by eye.
- **Active (`Hold Q`):** triggers an activation chirp and ramps `scan_strength` to `1.0` (`3.0/s` attack, `1.5/s` decay), projecting a `30 m` spherical shader pulse around the player that boosts iron (`vec3(1.0, 0.28, 0.12)`) and ice (`vec3(0.20, 0.70, 1.0)`) emission by `+1.8×` through solid rock.
- **Live O(1) Composition HUD:** displays exact real-time percentages of remaining asteroid volume (`Scan ●  iron 16.4%  ice 10.4%  basalt 54.4%  regolith 18.9%`), updated incrementally on every voxel edit.
- **Extended overlay modes (Alpha/Beta):** structural stress, thermal load, power radius, logistics throughput.

### 4.3 In-world machine telemetry & de-overlapped look-at panel (`machine_panel.gd`)
- **Two-tier in-world hierarchy (no overlapping 3D text):**
  1. **Ambient nameplate:** Every machine has a compact child `Label3D` above it showing its at-a-glance status from across the shelf (`Furnace [38%]\nin 10 iron 5 ice · out 0 ingot 8 steel` or `Mining Rig\nmining · out 4`).
  2. **Look-at diagnostic panel:** When the player aims within a `0.82` view-cone dot product and `9.0 m` range of any machine, `MachinePanel` **automatically hides that machine's permanent nameplate (`child.visible = false`)** and displays a high-contrast `no_depth_test` diagnostic card aligned to the player's local `up` vector (`+1.6 m` above the machine):
     - Header (`Furnace`, `Fabricator`, `Mining_rig`, `Storage`, `Generator`)
     - Live formatted `In:` and `Out:` inventories (`10 iron ore, 5 ice` / `empty`)
     - Power status (`Power: OK` or `Power: NO POWER`)
     - Active recipe & rating (`10 iron + 5 ice -> 8 steel`, `4 steel -> 2 beams`, `120 kW · 16 m radius`).
  3. **Automatic restoration:** Looking away or targeting a different machine immediately restores the previous machine's permanent nameplate (`_restore_labels()`).
- **Direct interaction (`E`):** Pressing `E` near any machine automatically deposits all accepted cargo materials (`near.accepts(mat)`) or, if the player has no matching inputs, pulls finished output items into suit cargo up to `CARGO_CAP`.

### 4.4 Factory overview (wrist terminal — Alpha/Beta)
- **Production:** per-item produced/consumed/net; search/sort.
- **Power:** generation, draw, storage, priority; graph.
- **Heat:** generation, dissipation, margin; graph.
- **Logistics:** routes, backlog, ETA; alerts.
- **Structures:** stress map; failing members.
- **Alarms:** list with severity, location, fix hint.
- **Claims:** ore remaining, mass, spin, depletion.
- **Tabs:** Overview / Production / Power / Heat / Logistics / Structures / Claims.

### 4.5 Map
- 3D orrery with orbits, asteroids, stations, ships, routes, claim boundaries, hazards, factions.
- **Filters:** resources, contracts, routes, threats, faction, player.
- **Interactions:** select, inspect, plot course, set waypoint, plan transfer, hail.
- **Time control:** 1×/10×/60×; shows transfer windows.
- **Co-op:** shared markers, pings, player positions.

### 4.6 Suit Cargo Manifest (`I` — proven in vertical slice)
- **Header & capacity bar:** `SUIT CARGO`, live unit counter (`69 / 200 u` or `200 / 200 u  FULL`), close button (`✕`), and a styled `ProgressBar` whose fill shifts from cyan (`<80%`) to amber (`≥80%`) to crimson (`100% FULL`).
- **Manifest valuation:** live summary line (`Manifest value: 222 cr   ·   7 item types`).
- **17-Material Visual Slot Grid (3 columns, 6 rows):**
  - Covers every material that can enter suit cargo, including iron/steel/beam/frame/concentrate/brick, copper ingot, wafer, wire, circuit, control unit, iron/ice/copper/silicon ore, basalt, and regolith.
  - Each slot card (`190 × 92 px`) displays a mineral color chip (`38 × 38 px`), material name, bold unit count (`18 u`), value/role tag, and rich hover tooltip (`Materials.description_of(mat)`). Empty slots (`0 u`) dim to `55%` opacity.
- **Slot Selection & Waste-Rock Jettison Controls:**
  - Clicking any slot highlights its border (`2 px` high-alpha mineral tint) and updates the action bar (`Selected: 9 basalt`).
  - **Jettison 1:** permanently vents `1 u` of the selected material.
  - **Jettison stack:** permanently vents the entire selected stack.
  - **Vent all rock:** one-click purge that dumps all **Basalt** and **Regolith** simultaneously (`Vented 23 units of rock`), immediately freeing suit capacity after a demolition blast.

### 4.7 Claim Board (`M` — Alpha Phase 2)
- Centered modal listing every claim: name, sector, resource tag, description, visited/current status, live iron/ice composition, mass, and license state.
- Locked claim → **Unlock N cr**; unlocked → **Travel**; current → disabled `CURRENT`.
- Opening releases the mouse, stops the player, closes build/inventory/terminal UI, and blocks world actions.
- Travel instantly swaps the live asteroid, machines, terminal, and player return point; claim state persists per claim.
- `M` / `Esc` close.

### 4.8 Assay Terminal (`T`) & Contracts
- **Centered modal (`BELT ASSAY TERMINAL`):**
  - Header summary: `Credits: 60   ·   Charges: 2   ·   Drill Mk 1 (3.5 m)` and `Charter: 0/6 beams delivered`.
  - **Itemised `SELL CARGO` table (11 rows):** Dedicated row for each processed commodity (**Iron Ingot `5 cr/u`**, **Steel `12 cr/u`**, **Steel Beam `30 cr/u`**, **Iron Concentrate `3 cr/u`**, **Machine Frame `80 cr/u`**, **Regolith Brick `2 cr/u`**, **Copper Ingot `8`**, **Wafer `10`**, **Wire `6`**, **Circuit `25`**, **Control Unit `120`**) with live unit count, unit price, a quantity **SpinBox (`1..stock`)**, **Sell** button (sells exact SpinBox quantity), and **All** button (sells all units of that single commodity without touching other stock). Rows with `0 u` dim and disable automatically.
  - **Raw material notice:** Explicitly informs the player that raw ore and rock have no buyer and points to the Suit Cargo Manifest (`I`) to jettison rock.
  - **Charter Contract button:** `Deliver beams to charter (3/6, +400 cr)` — accepts partial or full beam deliveries from suit cargo, pays out `+400 cr` on reaching `6/6`, and locks to `Charter complete (+400 cr paid)`.
  - **Cold Forge Contract button:** unlocks after the charter; `Cold Forge: 2/4 frames · 4/6 beams (+900 cr)`, enabled only when both cargo requirements are met, then locks to `Cold Forge complete (+900 cr paid)`.
  - **Electronics Contract button:** unlocks after Cold Forge; `Electronics: 2/2 control units · 6/6 circuits (+1200 cr)`, then locks to complete.
  - **Equipment buttons:** `Buy demolition charge (10 cr)` and `Upgrade drill (50 cr)`.
- **Campaign Contract Board & Codex (`J` / `K`):** board with faction filters, active tracking, tutorial replay, and searchable codex.

---

## 5. Onboarding

See `01-core-loop.md` §8 for the 30-minute beat sheet. UX rules:
- Teach one verb at a time; never more than two new keys per beat.
- Use the world, not a modal: highlight the vein, the rig, the build spot.
- Failure is impossible in the tutorial claim.
- "Veteran start" skips to the first contract with a seed rig and basic tech.
- Codex entries unlock as the player encounters systems; no front-loaded manual.
- The first machine panel explains one number (rate) and one constraint (power).

---

## 6. Accessibility

### 6.1 Visual
- Colorblind palettes (deuteranopia, protanopia, tritanopia); icons + patterns.
- Text size 100–200%; UI scale; high-contrast mode.
- Subtitles with speaker labels, size, background, and direction; closed captions for important sounds.
- Reduce motion: camera shake, weapon bob, FOV shifts, screen effects.
- Motion sickness: FOV 60–110, vignette, snap turn, horizon lock, third-person option for building? (experimental), camera smoothing, disable head bob.
- Photosensitivity: flash reduction, bloom toggle, laser intensity.
- HUD opacity, minimal mode, hide during photo mode.

### 6.2 Auditory
- Separate volume sliders: master, music, SFX, voice, radio, UI.
- Mono audio; visual cues for directional sounds (alerts, pirates).
- Subtitles for radio/VO; caption for machine alarms.
- No audio-only critical information.

### 6.3 Motor
- Full remap; toggle/hold; sticky keys; one-handed layouts.
- Aim assist (optional), auto-mine hold, auto-walk.
- Adjustable build rotation/nudge; no rapid tapping required.
- Pause anytime in single-player; co-op pause only if host and all agree (or server config).

### 6.4 Cognitive
- Difficulty sliders (see `01-core-loop.md` §7).
- "No fail" mode.
- Quest markers, objective log, waypoints.
- Plain-language machine panels; no hidden formulas.
- Tutorial replay; codex search.
- Time acceleration; no real-time pressure in single-player.

### 6.5 Representation
- Customizable contractor: body type, skin tone, hair, voice, pronouns; no gender-locked gear.
- Crew diversity; accessibility aids visible in-world (prosthetics, exosuits).
- Localization-friendly UI; no text baked into textures.

---

## 7. Art direction

### 7.1 Pillars
- **Used future:** welded, patched, labeled, dirty. Machines look repairable, not magical.
- **Human scale:** 1.8 m player; 2–10 m machines; 20–150 m asteroids; the scale is legible.
- **Warm industry vs. cold void:** sodium/amber work lights, teal/cyan instrument glow, deep blue-black space.
- **Readable silhouettes:** each machine family has a distinct shape; color-coded ports; hazard stripes.
- **Physical detail:** bolts, hinges, cables, warning labels, wear, dust, footprints.

### 7.2 Palette
| Element | Colors |
|---|---|
| Rock | Ochre, rust, slate, bone, ice-blue |
| Machinery | Safety orange, cream, gunmetal, teal accents |
| UI | Amber primary, cyan secondary, red alerts, green valid |
| Space | Deep blue-black, Erebus bands (ochre/cream), Nyx glints |
| Vugs | Crystal violets/greens, bioluminescent teal, precursor gold |

### 7.3 Materials and shaders
- Triplanar rock materials with macro/micro variation; no obvious tiling.
- PBR metal/plastic; edge wear; decals; dust accumulation; heat discoloration.
- Glass with grime; lights with bloom; volumetric dust in shafts.
- Stylized realism: readable, not photoreal; low-poly facets are acceptable and performant.

### 7.4 Lighting
- Harsh directional sunlight; long shadows; Erebus ring light.
- Player headlamp/flashlight; machine work lights; emergency red.
- Baked GI for static interiors + dynamic lights; volumetric shafts in vugs.
- Shadow/light as gameplay: solar power, heat, hiding, navigation.

### 7.5.1 Alpha Phase 4 art/audio implementation
- **Machine kit:** reusable low-poly bases, bolts, yellow/black warning stripes, emissive status lights, pipes, vents, cooling fins, hoppers, arc electrodes, assembler arms, sinter rams, and belt rails applied to every machine family.
- **Procedural audio:** `tools/gen_audio.py` synthesizes 11 WAVs (ambience, drill, furnace, belt, scan, charge arming, explosion, pickup, success, UI click, rock break); `AudioManager` loops ambience/drill/machine beds and fires positional one-shots.
- **VFX:** primitive blast flash, drill chips, and expanding scan ring (`game/world/vfx.gd`).
- **Onboarding:** deploy overlay with title/tagline/controls, tutorial `STEP n/9` banner, clean first-scan handoff.

### 7.5 VFX and tactile game-feel matrix ("The Juice Table")
Every player verb and factory state drives a coordinated triad of **visual particles/shaders**, **camera/UI micro-motion**, and **structure-borne audio**:

| Moment / Verb | Visual & Shader Juice | Camera / HUD Micro-Juice | Acoustic / Suit-Conduction Juice |
|---|---|---|---|
| **Drill Bite (`Hold LMB`)** | Mineral-colored rock chips + hot orange spark cone at contact point; target voxel face warms with a localized glowing heat decal | `DrillBar` fills smoothly under reticle; 0.15° high-frequency tool vibration (disabled in Reduce Motion) | Low-pass contact hum whose fundamental pitch shifts by hardness (soft crunch in 0.6 regolith; high metallic whine in 1.6 iron) |
| **Voxel Break (`progress >= 1.0`)** | Puff of zero-g dust; `0.35 m` emissive mineral pickup pops out at `+0.6 m` local offset and tumbles at `1.5 rad/s` | Reticle briefly pulses outward; `MassFlash` pops `-2.5 t (0.00%) · spin +0.01% · 10 ms` | Crisp brittle fracture snap followed by a brief sub-bass pressure thump |
| **Magnetic Pickup (`< 4.5 m`)** | Pickup accelerates at `9 m/s` along a curved trajectory toward the player's hip pack | Compact HUD cargo summary ticks upward; "+1 iron ore" flash | Rapidly ascending harmonic tick as chunks snap into the collector (`+15 cents` per consecutive pickup within 1.5 s) |
| **Cargo Full Bounce (`200/200 u`)** | Pickup halts at `1.4 m` radius and drifts tangentially off the suit field | Cargo label flashes `FULL` in amber-red | Dull magnetic reject buzz (2-tone descending interval) |
| **Rock Jettison (`Vent all rock`)** | Burst of grey basalt/regolith dust puffs outward from the suit pack and fades into vacuum | Capacity bar drops smoothly from crimson/amber back to cool cyan | Sharp pneumatic airlock vent hiss |
| **Demolition Charge (`G` → `H`)** | Planted charge pulses a 2 Hz red beacon orb; detonation (`H`) triggers a white-amber flash, radial dust ring, 4 m carved crater, and 10–15 arcing glowing ore clusters | 250 ms low-frequency camera impulse scaled by inverse distance; `MassFlash` displays `-263 t (0.43%) · spin +0.34%` | Ascending 400 ms capacitor whine on `H`, 80 ms vacuum silence, then a heavy seismic sub-bass boom conducted through the asteroid crust |
| **Sub-Surface Scan (`Hold Q`)** | `asteroid.gdshader` ramps `scan_strength` (`3.0/s`), sweeping a 30 m emissive wave that lights iron veins rust-orange (`1.92×`) and ice veins cyan-blue through solid rock | `Scan ○` badge fills to `Scan ●`; live composition percentages shimmer | Sonar ping chirp on activation (`beep.wav`), layered with a faint crystalline hum proportional to nearby ore percentage |
| **Machine Cycle (Furnace / Fabricator)** | Furnace grate emission ramps `0.5× → 1.9×` orange-white over the 6 s smelt; Fabricator rotor accelerates from `0.2` to `2.4 rad/s` over the 4 s beam cycle | Look-at diagnostic card updates progress and `In / Out` counts live at 10 Hz while hiding the ambient nameplate | Deep combustion/induction roar on furnace peak; rhythmic servo clatter and pneumatic ingot/beam ejection clunk |
| **Charter Tranche / Completion** | Assay Terminal screen flashes emerald cyan; BAA charter seal locks in | HUD `Charter:` line turns bright emerald green (`COMPLETE · +400 cr paid`); top banner celebrates completion | Triumphant 3-note industrial brass/synth chord + Mags radio acknowledgement |

Budget: GPU particles + CPU debris caps; all camera shake/bob strictly respects the Reduce Motion accessibility toggle.

### 7.6 UI art
- Industrial instrument aesthetic: amber CRT, stamped labels, toggle switches.
- Clean sans-serif for data; monospace for numbers; hand-scrawled annotations for flavor.
- Consistent icon set; color + shape coding; no thin hairlines at 1080p.
- Diegetic frames (wrist terminal, machine panel) but readable at a glance.

---

## 8. Audio

### 8.1 Direction
- **Diegetic industrial:** drills, pumps, crushers, servos, alarms, metal groans, airlocks.
- **Vacuum:** external sounds muffled/absent; structure-borne sound through suit; radio.
- **Music:** ambient industrial, low drones, percussion from machinery; swells for discovery/arrival; quiet for building.
- **Radio:** characters, chatter, distress calls; optional subtitles.
- **Silence:** used deliberately for space and tension.

### 8.2 Systems
- 3D positional audio; occlusion; reverb zones (cave, station, vacuum).
- Dynamic mix: prioritizes alerts, radio, tool, music ducking.
- Machine loops with variation; startup/shutdown; load-based pitch.
- Structural creaks as warning; ore chime; scan pulse.
- Accessibility: mono, visual cues, captions.

### 8.3 Voice
- 4 main characters + contractor + radio dispatcher; ~2,500–4,000 lines at launch.
- Barks: effort, warning, discovery, combat, co-op.
- Localization: record EN; subtitle/localize others at launch or post-launch.
- No AI voice cloning; human actors; if TTS for barks, clearly disclosed and curated.

### 8.4 Music
- 60–90 min original score; stems for dynamic layers.
- Themes: discovery, industry, danger, factions, ending.
- Licensed music avoided at launch (cost/legal); option for streamer-safe mode.

---

## 9. Narrative design

### 9.1 Delivery
- **Environmental:** derelicts, logs, graffiti, failed machinery, precursor ruins.
- **Radio:** Mags, faction contacts, distress calls; optional.
- **Contracts:** story missions with choices; no mandatory cutscenes >60 s.
- **Codex:** lore entries unlocked by discovery; searchable.
- **Endings:** 3 major endings; faction epilogues; sandbox continues.

### 9.2 Characters
| Character | Role | Voice | Arc |
|---|---|---|---|
| **Mags** | Dispatcher/mentor; former rockhound | Warm, dry, seen-it-all | From cynic to believer in the player |
| **Director Voss** | Meridian Combine | Polished, threatening, persuasive | Antagonist/partner depending on choices |
| **Sable** | Freehold fixer | Fast-talking, loyal, morally flexible | Tests loyalty vs. survival |
| **Dr. Imani Okoro** | Lyceum xenoarchaeologist | Curious, ethical, reckless | Discovery vs. preservation |
| **The Custodian** | Precursor AI | Fragmented, alien, logical | Mirror of the player's industry |

### 9.3 Story beats
- **Act I:** routine claim → precursor fragment → Meridian interest → first choice (sell/share/hide).
- **Act II:** sector expansion → evidence Nyx was engineered → faction patron → claim war.
- **Act III:** orbital industry → discovery of the engine's purpose → faction crisis.
- **Act IV:** Foundry Ring → final choice (Ignite/Seal/Sell) → epilogue → sandbox.

### 9.4 Tone guardrails
- No chosen-one prophecy; the player is competent labor, not royalty.
- No grimdark nihilism; humor and camaraderie leaven the danger.
- No exposition dumps; lore is optional and environmental.
- No faction is purely evil; each has a coherent incentive.
- The ending is about **what you built**, not a boss fight.

---

## 10. Co-op

### 10.0 Alpha Phase 3 implementation (host-authoritative foundation)
- **Session UI (`C`):** Host on port 7777 (up to 4 peers), join LAN/loopback IP, leave; live status.
- **Remote players:** colored interpolated proxies with name labels; 20 Hz transforms; host relays clients.
- **Shared world:** voxel edit batches at 10 Hz; clients send to host, host applies/relays; host edits broadcast.
- **Shared machines:** net-id registry; host broadcasts placement/removal and serialized state at 4 Hz; clients freeze machine/belt simulation while connected. Client B-placement, X-dismantle, and E deposit/collect are host requests.
- **A3.2:** host-authoritative shared pickups (spawn/collect) and charge beacons (placement/detonation); belt item positions replicate at 4 Hz for client visuals.
- **Crew progression (A3.3):** shared host-owned crew bank and charter/Cold Forge state; individual cargo, tools, and suit.
- **Remaining limits after hardening:** the host cargo mirror bootstraps from the client’s first snapshot and movement is client-reported; full server-side inventory/movement and interest management at sector scale remain; host migration snapshot/backup is implemented. Claim licenses/travel and F5/F9 are disabled online. Automatic reconnect/resume is implemented.

### 10.0.1 A3.3 — Crew economy & client visuals
- **Shared crew bank:** host-owned balance; client machine placement/removal is cost/range validated and paid/refunded from the crew balance; wallet changes sync.
- **Shared contracts:** charter/Cold Forge counters and rewards are host-authoritative; client deliveries go through host requests and crew state sync.
- **Client visuals:** rotors, glow, and mining drills animate from host-synced processing/progress without client simulation.
- **Validation:** client edit batches capped and range-checked; build/dismantle range and build costs checked on host.
- **Hardening:** crew buys/upgrades, charge placement, sells, jettison, deposits, collects, pickups, and contract deliveries are host-request driven and validated against a host cargo mirror; edits/builds/interactions are range- and rate-limited. Rejected edits roll back on the client. Residual trust is limited to the first cargo snapshot and client-reported movement.

### 10.1 Structure
- 1–4 players; drop-in/out; host-authoritative at launch; dedicated server post-launch.
- Shared claim, factory, logistics, blueprints, contracts, and story progress.
- Individual inventories, tools, suit upgrades, and cosmetic customization.
- **Roles are emergent:** Prospector (scan/mine), Rigger (build/repair), Operator (power/logistics), Quartermaster (contracts/market). Players can swap gear; no hard class lock.

### 10.2 Permissions
| Permission | Owner | Operator | Guest |
|---|---|---|---|
| Edit routes | ✓ | ✓ | Request |
| Delete modules | ✓ | ✓ | ✗ |
| Access storage | ✓ | ✓ | ✓ (read) |
| Use blueprints | ✓ | ✓ | ✓ |
| Start contracts | ✓ | ✓ | ✗ |
| Change claim settings | ✓ | ✗ | ✗ |
| Kick/ban | ✓ | ✗ | ✗ |

- Permissions configurable per session; no griefing by default.
- Deconstruction locks; friendly fire off; claim ownership plate.

### 10.3 Social UX
- Ping system: location, item request, danger, build here, route issue.
- Text chat; optional voice (platform).
- Party panel: health, suit, location, task.
- Shared markers on map/HUD.
- Crew log: who built/delivered what; light attribution.
- Join-in-progress: spawn at rig/station; inventory preserved.

### 10.4 Networking
- Server owns voxel edits, factory tick, routes, contracts.
- Client predicts player movement/tools; reconciles.
- Voxel edits: RPC with chunk version; conflict resolution by server; rollback rare.
- Interest management: only nearby asteroids/machines replicated in detail; far state aggregated.
- Save migration/host transfer; dedicated server config.

---

## 11. Modding

### 11.1 Scope
- **Data mods:** items, recipes, machines, techs, contracts, biomes, vugs, factions, localization.
- **Script mods:** GDScript API for custom machines, behaviors, UI panels, commands.
- **Asset mods:** models, textures, audio, UI; glTF/PNG/OGG.
- **Total conversions:** supported via data + scripts, within performance budgets.

### 11.2 API principles
- Stable, documented API; semantic versioning.
- Sandboxed script environment (no arbitrary OS access by default).
- Event hooks: tick, machine, player, contract, voxel edit, save/load.
- Data validation; clear error messages; mod load order; dependency resolution.
- Version compatibility; graceful disable on mismatch.

### 11.3 Distribution
- Steam Workshop at 1.0; in-game browser; subscribe/enable/disable.
- Local mod folder; manifest with ID/version/dependencies.
- Mod collections; server-side mod lists; client verification.
- No paid mods at launch; curated showcase.

### 11.4 Safety
- No executable code outside the sandbox; no auto-download from untrusted URLs.
- Performance budget warnings; mods can be flagged.
- Save compatibility: modded saves marked; missing mods warn.

---

## 12. Photo mode and sharing

- Free camera; FOV; roll; depth of field; exposure; filters; hide HUD/player.
- Pause simulation (single-player) or freeze frame (co-op with consent).
- Screenshot to disk/Steam; share blueprint; base tour mode.
- Photo challenges/community features post-launch.

---

## 13. Localization

- Launch: EN, DE, FR, ES, PT-BR, RU, ZH-Hans, JA, KO (at least subtitles/UI).
- All text in data tables; no baked text; plural/gender rules; font support (CJK, Cyrillic).
- UI expansion 30%; avoid abbreviations; context notes for translators.
- VO: EN at launch; localized VO post-launch if demand.
- Cultural review for faction names, hazards, and humor.

---

## 14. Achievements and meta

- 40–60 achievements: first carve, first automation, first charter, 1M cr, zero-gravity build, collapse survivor, mass driver, co-op milestones, endings.
- No achievements for grind (e.g., "mine 1M ore") unless they track a meaningful milestone.
- Steam achievements, cloud saves, rich presence.
- Statistics page: hours, claims, ore mined, machines built, blueprints, deaths, charters, endings.

---

## 15. Acceptance criteria

- [ ] A new player can complete onboarding and the first contract without external help.
- [ ] All critical actions are remappable and controller/Steam Deck playable.
- [ ] HUD communicates suit, tool, cargo, alerts, and objective at a glance.
- [ ] Build mode, scanner, machine panel, factory overview, map, inventory, contracts, and codex are functional and consistent.
- [ ] Accessibility options (visual, auditory, motor, cognitive) are implemented and tested.
- [ ] Art direction is readable at 1080p and holds 60 fps on target hardware.
- [ ] Audio mix prioritizes alerts/radio; vacuum/silence is intentional; captions exist.
- [ ] 4-player co-op supports permissions, pings, shared blueprints, and drop-in/out.
- [ ] Mod API supports data/script/asset mods with validation and Workshop distribution.
- [ ] Photo mode and sharing work without breaking simulation/saves.
- [ ] Localization pipeline supports 9 languages without baked text.

*Next: `08-content-plan.md`.*
