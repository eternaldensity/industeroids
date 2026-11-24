# Stage 4 — Design Synthesis

**Status:** Complete
**Inputs:** `01-market-landscape.md`, `02-teardowns.md`, `04-data-benchmarks.md`
**Purpose:** Convert research into a defensible design thesis, pillars, scope boundaries, and testable hypotheses before writing the specification.

---

## 1. The thesis, refined

The initial thesis was *"the asteroid is the factory."* Research sharpens it:

> **Industeroids is a first-person industrial game about turning a finite, physically simulated asteroid into a working factory — and then deciding what that factory becomes when the rock is gone.**

Three ideas do the differentiation:

1. **Embodied extraction.** The player stands in the hole they made. Mining, building, and logistics share one physical space. This is Satisfactory's embodiment applied to Deep Rock's destructible rock.
2. **Mass as a first-class resource.** Removing material changes the asteroid's mass, balance, spin, structural stability, and orbital logistics. The factory is never free of the rock. This is Shipbreaker's physicality applied to Factorio's industry.
3. **Finite claims, persistent charters.** Asteroids deplete. The campaign is a sequence of claims, each of which can be consumed, converted into a permanent holding, or abandoned. Prestige is diegetic: the old factory stays in the world as infrastructure, not a deleted save.

The game is **not** "Factorio in space" and **not** "Deep Rock with conveyors." It is a new loop built from proven parts, with a clear emotional arc: *claim → carve → build → automate → exhaust → charter → begin again, stronger.*

---

## 2. Player fantasy and promises

### 2.1 The fantasy
> "I am a rockhound with a debt, a drill, and a talent for making dead rocks productive. I can feel the rock change as I cut it. I build machines I can walk up to and touch. When I leave, I leave a working factory behind — and my name on the charter."

### 2.2 Promises to the player
| Promise | How we keep it | How we could break it |
|---|---|---|
| **The rock is real** | Every ore vein is where the scanner says; every hole persists; mass and structure respond | Invisible walls, ore that respawns, cosmetic destruction |
| **My factory is mine** | First-person placement, blueprints, paint, naming, photo mode, persistent claims | Menu-only construction, arbitrary limits, forced resets |
| **Automation is earned, not assumed** | Manual play is viable and often optimal locally; automation removes drudgery | Hours of hand-feeding before the first belt |
| **The world pushes back** | Finite ore, heat, power, structure, orbital windows, market, rivals | Fake timers, arbitrary fail states, unreadable systems |
| **I can play my way** | Solo or 4-player co-op; combat optional; difficulty sliders; no hunger/thirst | Forced PvP, forced survival meters, one correct build |
| **My time is respected** | Short-session loops, time acceleration, offline charters, QoL | Grind walls, unskippable tutorials, 20-minute commutes |

### 2.3 Emotional targets
- **First 10 minutes:** awe (you are inside a rock in space) + agency (the drill works, the hole stays).
- **First hour:** ownership (a lit, powered, working outpost).
- **First 10 hours:** mastery (a chain you designed runs without you).
- **First 40 hours:** attachment (a claim you are proud of, and a hard decision about its future).
- **100+ hours:** legacy (a belt shaped by your charters) and self-expression (blueprints, ships, bases).

---

## 3. Pillars

Each pillar has a **design test**: if a proposed feature does not serve at least one pillar, it is cut or deferred.

### P1. The rock is the factory
**Meaning:** Mining and construction share one volumetric space. There is no "mine layer" and "base layer"; the hole you cut is the room you build in.

**Mechanics:**
- One voxel/material representation for terrain, ore, and built modules' anchors.
- Carving creates walkable floors, walls, ceilings, and anchor points.
- Buildings can be placed on natural rock or on player-built structures.
- Structural integrity is computed from the same representation.

**Test:** Can a player carve a room, anchor a smelter to its wall, and route a belt through the hole without switching modes or maps?

**Anti-pattern:** separate instanced mine levels; decorative destructible props; building only on a flat pad.

### P2. Mass has meaning
**Meaning:** Every tonne matters. Extraction changes inertia, spin, structure, and transport. The factory has a mass budget.

**Mechanics:**
- Asteroid mass and inertia tensor update as material is removed or added.
- Anchored modules add mass and load; heavy industry on a small rock can spin it up or stress it.
- Orbit/attitude changes affect docking windows and logistics.
- Moving a factory requires disassembly, thrust, fuel, and time.

**Test:** After mining 20% of a small asteroid, can the player *see and feel* the change (spin, route timings, structural warnings) and make a decision about it?

**Anti-pattern:** mass as a hidden stat; decorative physics; "move base" as a menu teleport.

### P3. Industry you can walk through
**Meaning:** The factory is a physical place, not a spreadsheet. Machines have bodies, ports, heat, noise, and maintenance access.

**Mechanics:**
- First-person build grammar: holograms, snapping, nudging, rotation, zoop, blueprint stamping.
- Belts/pipes are physical; items are visible; power/heat have visible cues (cables, radiators, glow, steam).
- Machine panels are in-world; remote management is available but optional.
- Maintenance is light: condition, spare parts, access panels; no tedious lubrication loops.

**Test:** Can a new player place a 10-machine production line in under 3 minutes and understand what it does by looking at it?

**Anti-pattern:** abstract crafting menus; factories that run off-screen with no visual presence; UI-only logistics.

### P4. Finite claims, lasting charters
**Meaning:** Depletion is the campaign engine. The end of a claim is a decision, not a failure. Prestige preserves legacy instead of erasing it.

**Mechanics:**
- Every asteroid has finite ore; scanner shows confidence and depletion.
- At depletion, the player can: abandon, convert to an AI-run holding, hollow it for habitation, or tow it (late game).
- **Charter** meta-layer: permanent licenses, doctrines, blueprint library, and a visible belt-wide legacy.
- Old claims remain visitable and produce a bounded trickle.

**Test:** At the end of a claim, does the player feel a meaningful choice rather than a forced reset?

**Anti-pattern:** infinite ore; a prestige button that wipes the world; old content becoming irrelevant.

### P5. The belt is a place
**Meaning:** The asteroid belt is a setting with orbits, traffic, factions, weather, and history — not a level-select screen.

**Mechanics:**
- Asteroids move on predictable orbits; transfer windows matter.
- Factions, contracts, markets, pirates, and anomalies create stories.
- Radio chatter, derelicts, precursor ruins, and environmental storytelling.
- The map is a 3D orrery, not a flat list.

**Test:** Can the player point at the sky and say what is happening and why they care?

**Anti-pattern:** static skybox; fast-travel menu; factions that exist only in text.

### P6. Automation without alienation
**Meaning:** Automation removes drudgery, not agency. Manual play remains viable and sometimes better. The player always understands what the machine is doing.

**Mechanics:**
- Manual tools are efficient at small scale; machines scale.
- Belts, drones, ships, and mass drivers each have clear tradeoffs.
- In-game ratio/throughput tools; production statistics; alarms.
- Programmable logic is optional and introduced late; no external calculators required.

**Test:** Can a player explain why a machine stopped without opening a wiki?

**Anti-pattern:** opaque throughput; mandatory spreadsheets; automation that plays the game for you.

### P7. Buildable, moddable, performant
**Meaning:** The game must run at scale and be extendable. Performance is a design constraint, not a late optimization.

**Mechanics:**
- Data-driven content; deterministic simulation; chunked voxel world; LOD.
- Mod API for items, recipes, machines, biomes, contracts, and UI.
- Performance budgets per system; automated benchmarks; golden saves.

**Test:** Does a 100-machine, 8-asteroid scene hold 60 fps on the target mid-range GPU?

**Anti-pattern:** content added without budgets; hard-coded systems; modding as an afterthought.

---

## 4. Opportunity matrix

| Proven pattern | Source | Our twist | Why it can win | Validation |
|---|---|---|---|---|
| First-person factory building | Satisfactory | Build inside a destructible rock, not on an infinite plane | Embodiment + consequence; trailers show carving and building in one shot | Vertical slice: 10-machine line in a carved room |
| Throughput arithmetic | Factorio | Physical belts with mass/heat; in-game ratio planner; finite feedstock | Same mastery, new constraints | Playtest: calculate a 3-machine chain in <60 s |
| Destructible terrain | DRG / Astroneer | Terrain is the factory floor and structure; carving is construction | No other factory game owns this | Prototype: carve a room, anchor a machine, stress warnings |
| Mass/inertia | Shipbreaker / ΔV | Asteroid mass changes spin, structure, orbit, logistics | Unique differentiator; generates stories | Prototype: mine 20%, see spin/route change |
| Logistics stations | DSP | Stations anchored to asteroids; physical drone/ship routes; orbital windows | Scales without belt spaghetti; space feels alive | Simulate 50 stations, 200 routes |
| Room templates + procgen | DRG | Procedural asteroid macro-shape + authored vugs | Navigable, memorable, content-efficient | Generate 100 asteroids; 80% distinct/navigable |
| Timed claim windows | Astronomics | Orbit + thrusters let player extend/shorten the window | Timer becomes a decision, not stress | Playtest: do players plan around windows? |
| Mobile base | Astro Colony | Multi-stage rig; moving is a project, not a teleport | Emotional arc of leaving a factory behind | Playtest: moving a base feels earned |
| Incremental prestige | Idle games | Diegetic charters; old claims persist as AI holdings | Preserves attachment; long tail | Playtest: do players prestige voluntarily? |
| Co-op factory | Satisfactory / DRG | Roles emerge from tools; shared blueprints; permissions | Social retention; streamer-friendly | 4-player network test at scale |

---

## 5. Originality audit

### 5.1 Closest competitors and the delta
| Competitor | What it owns | What Industeroids does differently |
|---|---|---|
| **Satisfactory** | First-person factory feel, scale, polish | Finite, destructible, physically changing asteroids; mass; charters; space |
| **Factorio** | Automation depth, throughput, modding | Embodiment, 3D spatial constraints, finite claims, physical logistics |
| **Dyson Sphere Program** | Interstellar logistics, megastructure payoff | First-person asteroid interiors; physical mass; co-op; no spherical-grid friction |
| **Deep Rock Galactic** | Destructible co-op caves, class roles | Persistent industry; automation; factory building; solo viable |
| **Hardspace: Shipbreaker** | Zero-g mass/cutting, hazard choreography | Construction and production, not just salvage; persistent base |
| **ΔV: Rings of Saturn** | Hard-sci-fi mining, Newtonian consequence | Accessible first-person; factory scale; co-op; less sim micromanagement |
| **Astro Colony** | Mobile voxel base, co-op | Focused core loop, polish, mass/physics, finite claims, better UX |
| **Astronomics** | Timed asteroid runs, bot automation | Embodied, persistent factory; deeper automation; physical consequence |

### 5.2 The ten differentiators
1. **Carve-to-build continuum** — one volumetric world for mining and construction.
2. **Mass budget** — extraction changes inertia, spin, structure, and logistics.
3. **Finite claims** — depletion drives the campaign; no infinite ore.
4. **Diegetic prestige** — old factories persist as AI-run holdings.
5. **Structural integrity** — mining and building have load-bearing consequences.
6. **Heat in vacuum** — radiators/coolant as a first-class factory constraint.
7. **Orbital logistics** — windows, drift, and transfer planning, not a menu.
8. **Authored vugs in procedural rock** — memorable interiors at content scale.
9. **Industrial roles in co-op** — prospector/rigger/operator/quartermaster, not combat classes.
10. **Deterministic material quality** — ore composition and fabrication precision, not RNG quality tiers.

### 5.3 What is *not* original (and that's fine)
- Belts, pipes, power, research, contracts, blueprints, co-op, modding. These are table stakes. We execute them to genre standard and spend originality budget on the ten differentiators.

---

## 6. Non-goals (scope protection)

These are explicit. A feature request that violates one requires a written exception in the decision log.

1. **No hunger/thirst/sleep survival meters.** Oxygen and suit power are short-term environmental constraints with generous reserves; they are not a survival game.
2. **No infinite ore in campaign or standard sandbox.** Creative mode may allow it; the core economy is finite.
3. **No full Newtonian flight simulation.** Assisted flight, anchor modes, and autopilot are default; a "sim" toggle can enable more.
4. **No real-time strategy combat layer.** Self-defense and optional pirate encounters only; no army micro.
5. **No PvP at launch.** Co-op is the social pillar.
6. **No procedurally generated quest text without hand-authored frames.** Contracts use authored templates and characters.
7. **No full-destruction physics on every bolt.** Structural simulation is coarse and telegraphed.
8. **No forced prestige.** The campaign can be completed without resetting; charters are an optional long-tail layer.
9. **No console/VR launch.** PC first; VR is a post-launch experiment, not a design constraint.
10. **No 500-recipe endgame at launch.** Target 200–280 recipes; depth over breadth.
11. **No always-online requirement.** Single-player and LAN/self-hosted co-op work offline.
12. **No generative-AI shipping assets without human art pass.** ComfyUI is a concept/texture assist, not a replacement for the art direction.

---

## 7. Design rules

1. **If it matters, it must be visible or instrumented.** No hidden throughput, hidden mass, hidden failure.
2. **Every system must have a manual verb and an automated verb.** Mining: drill → mining rig. Logistics: carry → belt/drone. Building: place → blueprint.
3. **No failure without a tell.** Structural collapse, heat damage, power loss, and depletion all have warnings and counters.
4. **The first hour must contain a complete loop.** Prospect → mine → refine → fabricate → build → power → automate → export.
5. **The player's time is the scarcest resource.** Time acceleration, offline progress, and QoL are design features, not concessions.
6. **The world is finite; the player's creativity is not.** Depletion creates decisions, not dead ends.
7. **Co-op must be designed, not ported.** Shared state, permissions, and roles from the first prototype.
8. **Performance is content.** A machine that cannot run at scale is not shipped.
9. **Every borrowed mechanic gets a twist or a reason.** No feature because "Factorio has it."
10. **When in doubt, cut scope and polish the core.** Astro Colony is the cautionary tale.

---

## 8. Hypotheses to validate in the vertical slice

| ID | Hypothesis | Test | Kill/pivot criterion |
|---|---|---|---|
| H1 | Carving a room and building in it is immediately satisfying | 10 first-time players, 30-min session | <60% build a machine in the carved room without help → simplify |
| H2 | Mass change is legible and interesting, not annoying | Mine 20% of a small asteroid; observe decisions | Players ignore it or find it frustrating → reduce/telegraph better |
| H3 | Finite claims create meaningful tension | Play a claim to depletion | Players feel punished → add conversion options, slow depletion |
| H4 | First-person factory building scales to 20+ machines | Build a 20-machine line | >5 min or high confusion → improve build grammar |
| H5 | Co-op roles emerge naturally | 4-player, 90-min session | Everyone does the same thing → add tool differentiation |
| H6 | The charter/prestige choice is attractive, not forced | End-of-claim survey | Players resent it → make optional, improve legacy payoff |
| H7 | Heat/structural constraints add depth without noise | 5 experienced factory players | They feel like chores → simplify to per-machine budgets |

The vertical slice is successful if H1, H2, and H4 pass and H3/H6 show clear signal. H5 can be prototyped later; H7 is a tuning question.

---

## 9. Scope envelope (from data)

| Dimension | Launch target | Benchmark basis |
|---|---|---|
| Items/resources | 120–170 | Factorio ~135 item-like; DSP 173; Satisfactory 196 |
| Buildings/machines | 60–90 | Enough families/tiers without cosmetic bloat |
| Recipes | 200–280 | Between DSP 160 and Factorio 309; below Satisfactory's 865 |
| Technologies | 90–130 | DSP 306 is too many for our team; Factorio 224 includes infinite |
| Raw resources | 7–9 | Learnable; biome identity |
| Backbone intermediates | 5–6 | Shared demand engine (see benchmark) |
| Max chain depth | 8–12 | Deep enough to plan; shorter than Factorio's 13 |
| First automation | 20–30 min | Genre onboarding promise |
| First orbital infrastructure | 18–28 h | Visible mid-game "wow" (revised from 8–15 h during spec review) |

---

## 10. Decision log (Stage 4)

| Decision | Alternatives considered | Rationale |
|---|---|---|
| First-person 3D | Top-down, isometric | Embodiment is the main differentiator vs. Factorio/DSP; proven by Satisfactory |
| Finite asteroids | Infinite nodes, regenerating belts | Depletion drives the campaign and the charter loop; infinite ore erases the thesis |
| Diegetic charter prestige | Classic reset, no prestige | Preserves attachment and long tail without betraying embodied work |
| Coarse structural sim | Full physics, no structure | Full physics is unshippable; no structure loses the fantasy; coarse graph is telegraphed and tunable |
| Heat as a constraint | No heat, full thermo sim | Heat is a distinctive factory puzzle in vacuum; full thermo is too complex; per-machine budget is enough |
| Deterministic material quality | RNG quality tiers (Factorio) | Avoids gambling/upcycling tedium; ties quality to ore composition and fabrication precision |
| 1–4 co-op | Solo only, 8-player | 4 is the sweet spot for roles and performance; 8 strains voxel/factory sync |
| PC first | Console/VR simultaneous | Scope; Godot/Steam; VR later if demand |
| 200–280 recipes | 400+ | Content budget; depth over breadth; mods can extend |

---

## 11. What Stage 5+ must specify

- Exact asteroid representation, generation, and destruction pipeline.
- Mining tools, stress, mass, and construction rules with numbers.
- Factory recipes, machine stats, power/heat/fluid models, and ratios.
- Logistics modes, route algorithms, and orbital mechanics.
- Progression, contracts, market, charters, and offline simulation.
- Controls, UI flows, onboarding, accessibility, art/audio direction, narrative.
- Godot architecture, data schemas, save format, multiplayer, performance budgets.
- Blender/ComfyUI pipelines, roadmap, staffing, risks, acceptance criteria.

*Next: `docs/spec/00-vision.md` and the full specification.*
