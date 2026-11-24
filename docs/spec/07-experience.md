# 07 — Experience

**Status:** Draft
**Version:** 0.1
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

### 2.1 Keyboard and mouse (default)
| Action | Key |
|---|---|
| Move | WASD |
| Jump / jetpack | Space |
| Crouch | Ctrl |
| Sprint | Shift |
| Interact | E |
| Primary tool | LMB |
| Secondary / alt mode | RMB |
| Tool wheel | Q (hold) |
| Scanner | F (hold) |
| Flashlight | L |
| Build mode | B |
| Rotate | R |
| Nudge | Arrow keys |
| Blueprint | T |
| Inventory | Tab |
| Map | M |
| Contracts | J |
| Codex | H |
| Ping | Middle mouse |
| Push-to-talk | V |
| Pause | Esc |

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

### 3.1 Default layout
```
┌──────────────────────────────────────────────────────────────────────┐
│ [compass / objective]                         [alerts / radio log]  │
│                                                                      │
│                                                                      │
│                          [reticle + context]                        │
│                                                                      │
│                                                                      │
│ [suit: O2 / power / cargo]                    [tool / mode / heat]  │
│ [quick slots]                                 [interaction prompt]  │
└──────────────────────────────────────────────────────────────────────┘
```

- **Suit:** oxygen, power, cargo mass, health/radiation dose.
- **Tool:** current tool, mode, battery/heat, wear.
- **Reticle:** contextual (mine, build, interact, scan); shows target material/validity.
- **Compass:** objective marker, cardinal direction, waypoints.
- **Alerts:** prioritized; audio cue; no more than 3 visible at once.
- **Radio log:** last 3 lines; expandable.
- **Quick slots:** 4–8; tools/consumables.
- **Minimal mode:** hide most HUD; contextual only.
- **Colorblind modes:** deuteranopia/protanopia/tritanopia palettes; icons + text, not color alone.

### 3.2 Reticle states
| State | Visual | Action |
|---|---|---|
| Mine | Expanding ring; material color; hardness | LMB drill |
| Build | Green/red hologram; anchor count | LMB place |
| Interact | Hand icon; label | E |
| Scan | Pulse ring; progress | Hold F |
| Invalid | Red X; reason text | — |
| Combat | Crosshair; hit marker | LMB fire |

---

## 4. Key screens and flows

### 4.1 Build mode
- **Entry:** B; radial category; last-used module.
- **Hologram:** footprint, height, anchors, ports, clearance, power/heat/fluid stats, cost, mass.
- **Controls:** rotate (R), nudge (arrows), zoop (drag), snap toggle, grid size, blueprint stamp (T), undo (Ctrl+Z).
- **Validity:** green = valid; yellow = warning (weak rock, low power); red = invalid (no anchor, collision, no resource).
- **Info panel:** name, recipe/function, power, heat, throughput, mass, anchors, condition.
- **Blueprint mode:** select volume, save, name, tag, share; ghost stamp with missing-resource list.
- **Exit:** B/Esc; returns to previous tool.

### 4.2 Scanner
- **Passive:** material outlines within 20 m; ore glints; hazard icons.
- **Active (hold F):** 360° pulse; composition percentages; confidence; structural stress; heat; depth; anomaly signatures.
- **Overlay modes:** composition, structure, heat, power, logistics, ore value.
- **Confidence:** exact within 10 m; ±10% at 50 m; unknown beyond 100 m.
- **Markers:** player can tag veins/vugs for later; co-op shared.

### 4.3 Machine panel
- **Header:** name, tier, condition, power state, heat state.
- **Recipe:** current recipe, time, inputs/outputs, byproducts.
- **Rates:** actual vs. rated; utilization %; blocked reason.
- **Buffers:** input/output; fluid; heat.
- **Controls:** recipe select, overclock/underclock, priority, auto-repair, alarm thresholds.
- **Statistics:** last 1 h/24 h; produced/consumed; power/heat.
- **Maintenance:** condition, spare parts, calibrate, repair.
- **Plain language:** "Blocked: no iron concentrate" not "ERR_INPUT_42".

### 4.4 Factory overview (wrist terminal)
- **Production:** per-item produced/consumed/net; search/sort.
- **Power:** generation, draw, storage, priority; graph.
- **Heat:** generation, dissipation, margin; graph.
- **Logistics:** routes, backlog, ETA; alerts.
- **Structures:** stress map; failing members.
- **Alarms:** list with severity, location, fix hint.
- **Claims:** ore remaining, mass, spin, depletion.
- **Research/contracts:** quick access.
- **Tabs:** Overview / Production / Power / Heat / Logistics / Structures / Claims.

### 4.5 Map
- 3D orrery with orbits, asteroids, stations, ships, routes, claim boundaries, hazards, factions.
- **Filters:** resources, contracts, routes, threats, faction, player.
- **Interactions:** select, inspect, plot course, set waypoint, plan transfer, hail.
- **Time control:** 1×/10×/60×; shows transfer windows.
- **Co-op:** shared markers, pings, player positions.

### 4.6 Inventory
- Grid slots; mass; quick slots; sorting/filtering; search.
- Item tooltip: name, grade, mass, value, uses, recipes.
- Blueprints tab; data samples; contract items.
- **No weightless magic:** mass affects movement; transfer to containers/ships.

### 4.7 Contracts and codex
- **Contracts:** board with filters (faction, type, reward, distance); details; accept/track; active list; consequences.
- **Codex:** tutorial, controls, materials, recipes, machines, factions, lore, blueprints; search; cross-links.
- **Tutorial:** contextual cards; replayable; optional.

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

### 7.5 VFX
- Drill dust/sparks; rock chips; ore glitter; gas plumes; heat shimmer; coolant mist.
- Belt item flow; drone lights; ship thrusters; mass-driver launch.
- Structural dust/cracks; collapse debris; explosion shockwaves.
- UI holograms; scan pulses; build grid; route lines.
- Budget: GPU particles + CPU debris caps; no VFX that obscures gameplay.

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
