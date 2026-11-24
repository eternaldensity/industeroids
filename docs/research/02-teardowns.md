# Stage 2 — Mechanics Teardowns

**Status:** Complete
**Scope:** Ten deep teardowns plus three cluster notes, selected for direct relevance to Industeroids.
**Method:** Official wikis, developer talks/blogs, store pages, critic reviews, and documented community analysis. Numbers are cited where they matter; "design read" sections are inference, not fact.

> **How to read this:** each teardown ends with **Steal** (proven mechanics worth adapting), **Subvert** (a twist that makes it ours), and **Avoid** (documented failure modes). The goal is not to copy a game; it is to understand why its loop works and where its assumptions break when the world becomes a finite, physical asteroid.

---

## 0. Scorecard

| Game | Core fantasy | Destruction | Automation depth | Physicality | Persistence | What we most want |
|---|---|---|---|---|---|---|
| Factorio (+ Space Age) | Engineer an unstoppable factory | None | ●●● | Low | Base persists | Throughput legibility, shared intermediates, space platforms |
| Satisfactory | Walk through your factory | None | ●●● | Medium | Base persists | First-person build grammar, verticality, no-fail calm |
| DSP | Industrialize a star cluster | None | ●●● | Low | Multi-planet | Logistics stations, visible megastructure payoff |
| Deep Rock Galactic | Co-op dwarf miner | ●●● | None | Medium | Mission-only | Readable procedural caves, class roles, traversal |
| Hardspace: Shipbreaker | Debt-bound salvage worker | ●●● | None | ●●● | Career | Mass/inertia, cutting, hazard choreography |
| ΔV: Rings of Saturn | Hard-sci-fi belter | ●● | None | ●●● | Career | Newtonian consequence, licenses, ring setting |
| Astronomics | Remote asteroid mining corp | ●● | ●● | Low | Freighter | Timed asteroid windows, bot automation |
| Astro Colony | Mobile voxel factory | ●●● | ●● | Medium | Mobile base | Mobile industry, voxel construction |
| Hydroneer / Astroneer / Space Engineers | Physical building & digging | ●●● | ●● | ●●● | Persistent | Tactile verbs, terrain deformation, engineering |
| Incremental cluster | Numbers go up | Varies | Meta | None | Meta | Prestige cadence, offline progress, long tail |

---

## 1. Factorio (+ Space Age)

### Fantasy and loop
You are a crash-landed engineer on an alien planet. The first minutes are hand-mining and burner drills; the first hour is a spaghetti of belts and furnaces; the first ten hours are a machine that builds machines. The fantasy is **not exploration or embodiment** — it is **causal mastery**: you understand the whole system, and the system visibly grows because of your decisions.

Core loop: mine → smelt → craft → research → expand throughput → defend → launch rocket → megabase / infinite research. Space Age adds: build a space platform → harvest asteroids → travel to new planets → integrate planet-specific production → reach the solar system edge.

### Concrete systems worth studying

**Belts and throughput.** A basic belt moves 1.875 tiles/s and holds 8 items per tile (two lanes), for **15 items/s**; fast/express/turbo are 30/45/60. With belt stacking (Space Age), a turbo belt can reach 240 items/s. This makes throughput a **computable, visible quantity**. Players learn to think in belts per second, not "units."

**Machine ratios.** Assembling machine 1/2/3 have crafting speeds 0.5/0.75/1.25; a stone furnace is 1.0, steel/electric 2.0. Iron plate takes 3.2 s, so a yellow belt of ore feeds 48 stone furnaces or 24 electric furnaces. The game teaches ratios through **observation plus arithmetic**, and the community built calculators around it. The design is legible because every machine has one number that plugs into one formula.

**Shared intermediates.** Iron plates, copper plates, steel, electronic circuits, advanced circuits, and processing units appear in dozens of recipes. Our wiki extraction found **steel plate used in 73 recipes, processing units in 53, electronic circuits in 51** (out of 309). This creates:
- persistent demand that rewards overproduction,
- a reason to route multiple belts/trains into a "bus,"
- recognizable bottlenecks ("the factory is starved of circuits again").

**Modules, beacons, quality.** Modules trade space/power for speed/productivity/efficiency. Beacons broadcast module effects, creating dense "beacon farms." Space Age's **quality** adds five tiers (normal → legendary) with probabilistic upgrades and a recycler that returns ~25% of ingredients; high-quality items improve machine speed, module effects, etc. Quality is controversial: it adds a vertical optimization axis and a gambling/upcycling loop, but it also adds cognitive load and storage pressure.

**Circuits and logistics.** The circuit network (arithmetic/decider/constant combinators) lets players build conditional logic: enable trains, throttle power, control cracking, alarm on shortages. Logistics robots provide high-cost, low-throughput point-to-point movement. Trains provide high-throughput, low-flexibility routes. The game offers **multiple transport tiers with different cost/flexibility curves**, so players choose based on scale.

**Space platforms (Space Age).** A space platform is a **mobile factory**: asteroid collectors on the edge catch chunks, crushers turn them into iron/copper/carbon/ice, and thrusters on the south edge move the platform. The platform surface is one electric network; storage is deliberately limited; asteroids threaten the platform and must be shot down. This is the closest existing mechanic to "factory on an asteroid," and it validates the fantasy — but it is abstracted to a 2D grid and the platform is not physically mined.

### Progression and pacing
Science packs gate tiers; each pack is a production chain that forces integration of previous systems. The rocket launch is a mid-game goal, not the end; infinite research and megabasing are the long tail. Space Age stretches the curve with planet-specific logistics and a finale at the solar system edge.

### UX and quality of life
Blueprint library, ghost placement, copy-paste, undo, logistic requests, production statistics, power graphs, train manager, and Factoriopedia. These are not "nice to have" — they are the reason a 100-hour factory remains playable. Factorio's UI is dense but **consistent**: one tooltip grammar, one set of ratios, one map.

### Design read
**Steal:** throughput legibility; shared intermediates; multiple transport tiers; blueprints/ghosts/statistics; a visible "mall" that builds the factory; mobile factories as a late-game concept.
**Subvert:** make throughput **spatial and physical** — belts have length and mass, items can be damaged by acceleration, and the factory's layout is constrained by a real hole in a real rock. Make the "bus" a physical tunnel through an asteroid, not an abstract line.
**Avoid:** recipe bloat for its own sake; quality-by-RNG without a clear deterministic path; combat that becomes a chore; a UI that requires external calculators for basic play.

**Go beyond:** *Throughput with consequences.* In Industeroids, a belt feeding a smelter is also a **heat source** and a **structural load**. Overclocking a line increases heat and power draw; routing it through a thin asteroid wall may require reinforcement. The player still gets Factorio's arithmetic, but the answer changes when the rock changes.

---

## 2. Satisfactory

### Fantasy and loop
You are a FICSIT pioneer dropped onto an alien planet with a build gun. The fantasy is **embodied industrial ownership**: you walk through the factory you built, ride its belts, and see the sun set through its windows. The corporate satire (FICSIT, ADA) frames endless expansion as comic necessity.

Core loop: hand-craft → HUB milestones → automate basic parts → unlock tiers → build multi-floor factories → trains/drones → space elevator phases → nuclear / endgame.

### Concrete systems worth studying

**Build grammar.** The build gun uses holograms, grid snapping, soft/hard clearance, nudging, zooping (drag-build repeated pieces), and a dismantle mode that refunds materials. Conveyor belts can be built in straight or curved mode, up to 56 m per segment, with a 35° max slope. The player never opens a menu to place a belt; the world is the UI.

**Throughput.** Belts: Mk.1–6 = **60/120/270/480/780/1200 items/min**. Pipes: Mk.1/2 = 300/600 m³/min. Miners: Mk.1–3 = 60/120/240 per minute on a normal node; purity multiplies by 0.5/1/2; overclocking scales output linearly to 250% while power scales by **(clock/100)^1.321928** (250% ≈ 3.36× power). This creates a rich but learnable optimization space: overclock when the node is scarce, underclock when power or demand is scarce.

**Fluids and power.** Pipelines have head lift, pumps, valves, buffers, and sloshing behavior; power has generators, batteries, priority switches, and variable consumption. Fluids are the most common source of player frustration because they are less visually legible than belts — a key warning for any game that adds them.

**Blueprints.** The Blueprint Designer lets players save structures and stamp them. Blueprints are limited in size and cannot include certain buildings; this preserves the "build it yourself" feel while removing repetition. In 1.0, blueprint QoL improved, but players still ask for larger/more flexible blueprints — evidence that **QoL is a moving target**.

**World and progression.** The world is a handcrafted ~30 km² alien planet with biomes, creatures, caves, and collectibles. Resource nodes are **infinite**; the constraint is throughput and logistics, not depletion. The HUB/milestone system gates tiers; the MAM provides optional research; the AWESOME Sink converts excess production into coupons. Exploration is paced as a break from building, not a survival threat.

**No fail state.** There is no hunger, oxygen, or base destruction. Combat is shallow and avoidable. This is a deliberate accessibility choice: the game is a **creative optimization toy**, not a survival test. It broadens the audience enormously.

### Design read
**Steal:** first-person build grammar; holograms/snapping/nudging/zoop; verticality; no-fail calm; infinite-resource "flow" optimization; handcrafted landmarks for orientation; blueprint stamping; the "walk through your factory" reward.
**Subvert:** replace infinite nodes with **finite, depleting, physically changing asteroids**. The calm stays, but the player must decide when to abandon a claim. Make verticality literal: you build up the inside of a shaft, not on an infinite plane.
**Avoid:** fluid complexity without visual clarity; blueprint limits that feel arbitrary; performance collapse at scale; combat bolted on; a world that feels like a flat resource map with scenery.

**Go beyond:** *The factory as a place with a lifespan.* Satisfactory's factory is forever; Industeroids' factory is a **phase** in the life of a rock. The player's emotional attachment shifts from "my permanent base" to "my current masterpiece, and the charter it becomes." Photo mode, blueprint archiving, and a "museum" of retired claims turn loss into legacy.

---

## 3. Dyson Sphere Program

### Fantasy and loop
You are a mecha (Icarus) building a Dyson sphere across a star cluster. The fantasy is **cosmic-scale industrialization**: start on one planet, end with a star enclosed in solar collectors. The loop is Factorio-like (mine → smelt → assemble → research matrices) but the scale is planetary and interstellar.

Core loop: hand-mine → automate matrices → research → planetary logistics → interstellar logistics → Dyson sphere → repeat across stars.

### Concrete systems worth studying

**Belts and machines.** Belts move **6/12/30 items/s** (Mk.I–III). Assemblers have speeds 0.75/1.0/1.5/3.0; a mining machine extracts 30 ore/min per vein. The numbers are simpler than Factorio's, which keeps the early game approachable.

**Logistics stations.** The Planetary Logistics Station has **4 item slots**, up to **50 drones**, and 5,000 items per slot; it handles local supply/demand/storage. The Interstellar Logistics Station adds remote modes and vessels (base capacity 200, upgradable to 2,000), with warp unlocked by engine research. This is the game's killer abstraction: **you do not route every belt across a planet; you define supply and demand and let a fleet solve it.** It is the logistics model most worth adapting to a 3D asteroid belt.

**The Dyson sphere.** The endgame is a physical megastructure you design around a star. It is visible, permanent, and awe-inspiring. The payoff is not a number; it is a **thing in the sky**.

**Spherical grid.** Building on a planet uses a latitude/longitude grid that becomes distorted near poles. It is a constant source of layout friction. The lesson: **grid choice is a design decision with long-term UX consequences.**

### Progression and pacing
Matrix research gates tiers; each matrix is a production chain. The tech tree is broad but mostly linear. Dark Fog (combat update) adds hostile bases and defense, with a toggle to disable hostility — a good accessibility precedent. The game is single-player only; co-op is absent.

### Design read
**Steal:** logistics stations with supply/demand modes; visible megastructure endgame; low-friction early game; simple belt tiers; the mecha as a embodied avatar in a top-down world.
**Subvert:** make the logistics fleet **physical and attackable** — drones and ships traverse real space, can be lost, and create route risk. Make the megastructure a **belt-wide refinery** built from many asteroids, not a single UI project.
**Avoid:** distorted grids; copy-paste planetary templates; combat that feels bolted on; single-player-only if co-op is core to the fantasy.

**Go beyond:** *The belt as a logistics graph.* Industeroids can use DSP-style supply/demand stations, but each station is **anchored to an asteroid** and its throughput is limited by local storage, power, and structural integrity. When an asteroid's orbit changes, routes change. The player designs a **living network**, not a static spreadsheet.

---

## 4. Deep Rock Galactic

### Fantasy and loop
You are a dwarf employed by a heartless mining corporation, dropped into procedurally generated caves on Hoxxes IV. The fantasy is **co-op competence under pressure**: four distinct classes, darkness, bugs, and an escape pod. Missions are 15–25 minutes; the meta is cosmetics, overclocks, and promotions.

Core loop: select mission → choose class/loadout → descend → complete primary/secondary objective → call drop pod → extract → spend credits/resources → upgrade → repeat.

### Concrete systems worth studying

**Procedural caves with handcrafted rooms.** Ghost Ship's generator uses a pool of **119 handcrafted room templates across 10 biomes**, assembled by a cave graph, then dressed with biome-specific surfaces, flora, and debris. The result feels handcrafted because it *is* handcrafted at the room level. This is the single most important lesson for asteroid interiors: **procedural layout + authored set pieces**, not pure noise.

**Class interdependence.** Scout (grappling hook, flares), Engineer (platforms, turrets), Gunner (ziplines, shields), Driller (drills, tunnels). Each class changes how the team traverses and fights. No class is self-sufficient; the team composition is the strategy.

**Destructible terrain.** Virtually all terrain can be mined or drilled. Terrain destruction is a traversal tool (Driller makes shortcuts), a combat tool (cover), and a resource verb (mining). The game commits to **destruction as a first-class system**, not a gimmick.

**Mission variety.** 10 mission types (Mining Expedition, Egg Hunt, On-Site Refining, Salvage, Point Extraction, Escort, Elimination, Industrial Sabotage, Deep Scan, Heavy Extraction) each change the objective, cave shape, and pacing. Mutators/warnings add variance. Deep Dives chain three missions with persistent resources.

**Progression.** Class levels, weapon mods, overclocks (roughly 40 per class, with clean/balanced/unstable tiers), cosmetics, and a free seasonal performance pass. Overclocks are transformative build-defining items, not just +5% stats.

### Design read
**Steal:** room-template + graph generation; class roles with traversal identity; destruction as traversal; mission modifiers; short-session structure; overclocks as build-defining choices.
**Subvert:** make the "mission" a **claim contract** inside a persistent factory. The player still descends into a dangerous rock, but the hole they make becomes part of their base. Class roles become **industrial roles** (prospector, rigger, refiner, quartermaster), not combat classes.
**Avoid:** mission-only progression that resets spatial progress; combat that overwhelms the mining fantasy; procedural sameness after 20 hours; grind gates on overclocks.

**Go beyond:** *Authored vugs inside procedural asteroids.* Generate the asteroid's macro shape and ore distribution procedurally, but seed it with handcrafted "vugs" — crystal caverns, fossil chambers, collapsed shafts, alien machinery — that reward exploration and give each claim a story. Destruction connects them; the factory occupies them.

---

## 5. Hardspace: Shipbreaker

### Fantasy and loop
You are a debt-bound worker dismantling derelict spaceships in zero gravity. The fantasy is **dangerous, tactile competence**: every cut has a consequence, every object has mass, and the reactor is always a bad idea. The story is a critique of debt and corporate ownership.

Core loop: enter shift → inspect ship → plan cuts → depressurize → salvage components → avoid hazards → meet quota → upgrade tools → harder ships → story beats.

### Concrete systems worth studying

**Mass and force.** The grapple's effect depends on relative mass: light objects come to you; heavy objects pull you to them. Tethers apply constant force between two points and can chain objects together. The player's own mass and momentum matter. A community-observed threshold (~50 t) determines when a structure is affected by pushes/leaks/decompression — a useful example of a **simple mass threshold** that produces understandable physics.

**Cutting.** The cutter has a needle mode (vaporize soft material) and a bonesaw mode (cut along a plane). Ships are built from **4 m panels** (some 8 m) because cutting a 40 m mesh in one slice felt absurd. The reticle draws the cut line, so the player can aim precisely. Everything is technically cuttable, which creates both freedom and the risk of accidental catastrophe.

**Hazards.** Reactor meltdown, fuel leaks, coolant, electrical arcs, decompression, fire, and the furnace/processor/barge. Hazards are **legible systems**: each has a tell, a timer, and a mitigation. The player learns to sequence: depressurize before cutting, remove fuel before the reactor, etc.

**Shift structure.** Each shift is timed and tied to a debt payment; the player can return to the hab, upgrade, and take on a new ship. The quota creates tension without a hard fail (you can go into more debt). The narrative frames the grind as exploitation.

### Design read
**Steal:** mass-relative interaction; tethers/anchors; cut-line preview; hazard tells and sequencing; the "everything is salvageable" mindset; diegetic debt/contracts.
**Subvert:** salvage becomes **construction**. The player cuts asteroids not just to extract ore but to create rooms, anchor points, and structural spans. The cutter is a building tool as much as a mining tool.
**Avoid:** timers that punish exploration; repetition of ship layouts; a story that undercuts the sandbox; physics that makes building feel like fighting the engine.

**Go beyond:** *Mass is the factory's budget.* In Industeroids, every machine has mass; every tonne of ore removed changes the asteroid's inertia; anchoring a heavy refinery to a small rock can spin it up or crack it. The player must plan **mass budgets** the way Shipbreaker plans cuts. This is the mechanical heart of our differentiation.

---

## 6. ΔV: Rings of Saturn

### Fantasy and loop
You are a belter in the rings of Saturn, flying a Newtonian ship, mining ice and rock, and trying to survive an exploitative contract. The fantasy is **hard-sci-fi competence**: no shields, no magic, just thrust, mass, heat, and money.

Core loop: undock → fly to a rock → prospect → mine/fracture → collect ore → return/sell → refuel/repair → upgrade ship/crew → take on harder contracts.

### Concrete systems worth studying

**Newtonian movement.** The ship has thrusters, RCS, mass, fuel, and heat. Turning and stopping are deliberate. Time acceleration and autopilot reduce tedium without removing consequence. The game is top-down 2D, which makes the physics legible.

**Asteroid fracturing.** Rocks are destructible; mining lasers and drills break them into chunks; chunks have mass and can be collected. The ring is a dense, moving environment, not a static map.

**Economy and licenses.** Ore prices fluctuate; fuel, repairs, crew wages, and debt consume income. Licenses unlock ships/equipment and gate progression. Crew can be hired and assigned; ships are modular.

**Tone and presentation.** The game commits to a gritty, grounded aesthetic: realistic scale, no artificial gravity, no sound in vacuum (or heavily filtered), and a UI that feels like instrumentation. It is a niche product ($10, 100–200k owners) but critically respected.

### Design read
**Steal:** physical consequence; instrumentation-style UI; license-based progression; crew as a light management layer; time acceleration/autopilot as accessibility.
**Subvert:** bring Newtonian consequence into first person without requiring a physics degree. Use **assisted flight**, **anchor modes**, and **local gravity generators** to keep the fantasy while reducing frustration. Make the ring a 3D belt with orbital motion, not a 2D plane.
**Avoid:** onboarding that requires external tutorials; UI that hides critical state; a scale so realistic that the player spends minutes doing nothing.

**Go beyond:** *Orbital logistics as a scheduling game.* Asteroids move on predictable orbits; the player's factory can be anchored to one, but shipments must account for windows. A "transfer planner" shows launch windows; missing one costs time, not a fail state. This turns orbital mechanics into a **planning layer**, not a piloting chore.

---

## 7. Astronomics (direct comparable)

### Fantasy and loop
A top-down asteroid mining automation game. You work for Cube Corporation, send a command bot to asteroids passing through your claim, mine resources, automate with worker bots/cranes/turrets, return to your freighter, refine, sell, upgrade, and try to buy a ticket to Earth.

Core loop: select a passing asteroid (15–20 minute window) → land shuttle → scan → mine/tag resources → deploy bots/cranes/turrets → haul to shuttle → return → refine/sell → upgrade → repeat.

### What works
- **Time pressure without a hard fail.** The asteroid leaves; you lose the opportunity, not the run. This creates urgency and a natural session length.
- **Focused automation.** Worker bots, cranes, and mining turrets are readable, physical, and satisfying to watch. The game avoids conveyor spaghetti and stays approachable.
- **Strong tone.** Corporate satire, CUBO, and a clear "ticket home" goal give the sandbox a narrative spine.
- **Low price / low friction.** $20, top-down, controller-friendly, short sessions.

### What doesn't
- **Slow early game.** One bot and limited tools make the first hours grindy (multiple reviews).
- **Limited variety.** Asteroid layouts and mineral types repeat; no real hazards/threats at launch.
- **Small content ceiling.** 20–50k owners suggests the niche is narrow; the timer + bot loop is not enough for a mass audience.
- **UI/onboarding.** Tutorialization and information density are common complaints.

### Design read
**Steal:** timed claim windows; physical bot automation; a strong corporate/narrative frame; short-session respect; a clear "buy your freedom" goal.
**Subvert:** replace the top-down remote bot with **first-person embodiment** inside the asteroid; replace the timer-only pressure with **depletion + orbital drift + mass change**; let the player build a persistent factory, not just a temporary worksite.
**Avoid:** a slow first hour; content repetition; no hazards; a single asteroid archetype.

**Go beyond:** *The claim window is a contract, not a timer.* In Industeroids, the asteroid's orbit determines how long you can stay; the player can **change the orbit** with thrusters (at a cost) to extend the claim. That turns a timer into a strategic decision and a physical system.

---

## 8. Astro Colony (direct comparable)

### Fantasy and loop
A first-person voxel space factory game: mine asteroids, build conveyor belts and pipes, automate production, recruit astronauts, research, and move your entire base to new planetoids. Up to 8-player co-op.

Core loop: mine → belt → smelt → assemble → research → expand → move base → repeat. The mobile base is the unique hook.

### What works
- **Mobile industry.** Detaching your base and flying it to a new asteroid is a genuinely novel fantasy. It validates the "factory as a vehicle" idea.
- **Voxel destruction + construction.** Fully destructible asteroids and grid-based building.
- **Co-op.** Up to 8 players, shared base.
- **Logic automation.** Logic blocks allow creative control systems.

### What doesn't
- **Clunky UI and controls.** Hotbar/selector conflicts, difficult deletion, poor tutorialization (Steam discussions, Game8 review).
- **Slow, grindy progression.** Reviewers cite a slog, especially after the fourth star gate; large resource requirements (e.g., dirt) that must be mined manually.
- **Vestigial survival.** Astronaut needs feel bolted on rather than integrated.
- **Performance/multiplayer sync.** Long-standing complaints; late-game aimlessness.
- **Feature sprawl.** Conveyors + pipes + colonists + survival + voxels + logic + story, none of them best-in-class. 50–100k owners after years in Early Access is the result.

### Design read
**Steal:** mobile base; voxel asteroid construction; co-op; the emotional beat of moving your factory.
**Subvert:** make mobility **physically costly and strategic**, not a free reset. Moving a factory requires disassembly, thrust, fuel, and time; the asteroid's mass changes. The base is not a vehicle that trivially relocates; it is an **industrial parasite** that consumes a rock and moves on.
**Avoid:** feature sprawl; survival needs that dilute the factory loop; clunky hotbars; under-tuned grind; shipping co-op without sync discipline.

**Go beyond:** *The base is a living organism with a lifecycle.* Seed rig → anchored refinery → orbital shipyard → mobile drydock. Each stage changes what can be moved and what must be left behind. The player's attachment is to the **charter**, not a single immortal base.

---

## 9. Cluster note: Hydroneer, Astroneer, Space Engineers

**Hydroneer (1–2M owners).** First-person digging, washing, smelting, and selling; water pressure powers machines; co-op. It proves the **"dirt to product" physical fantasy** at a low price. Weaknesses: jank, limited automation depth, repetitive manual labor. *Transfer:* physical ore processing (crushing, washing, smelting) as a tactile chain; water/heat as visible utilities.

**Astroneer (2–5M).** Third-person terrain deformation, modular bases, oxygen tethers, no fail state, co-op. It proves **terrain deformation as play** can be approachable. Weaknesses: shallow automation, limited late game. *Transfer:* low-friction digging controls; terrain as a canvas; oxygen/power tethers as readable constraints.

**Space Engineers (2–5M).** First-person/third-person voxel engineering, ships, asteroids, modding, multiplayer. It proves **engineering sandbox longevity** and the demand for player-authored content. Weaknesses: jank, performance, onboarding, combat balance. *Transfer:* voxel asteroid mining; grid construction; modding API; the joy of a machine you built working.

**Synthesis:** the market rewards **tactile verbs + creative construction + co-op**, and punishes jank, poor onboarding, and feature sprawl. Industeroids must be *the polished, focused version* of this cluster: one verb (carve), one building grammar, one economic loop, polished to Satisfactory-level feel.

---

## 10. Cluster note: incremental mining and prestige

**Mining Mechs (200–500k), Super Mining Mechs (50–100k), DRG: Survivor (1–2M).** These games use mining as a **skin for incremental progression**: short runs, escalating numbers, meta-unlocks, prestige-like resets. They reach large audiences at low prices but have low session depth and high churn.

**Idle math.** Standard patterns:
- Generator cost grows exponentially (×1.1–1.15 per level); output grows linearly or exponentially.
- Prestige currency ≈ `(lifetime earnings)^0.5–0.8 × multiplier`; each reset grants a permanent multiplier.
- Offline progress is capped (e.g., 2 hours in Egg Inc.) and often converted at a reduced rate.
- The "prestige when the next milestone takes longer than a restart" heuristic is common.

**What to borrow:** the **charter meta-layer** — permanent licenses, belt-wide automation doctrines, offline contracts, and a visible "company rank" that persists across claims. Prestige should **preserve a blueprint/trophy** and make the next claim faster, not erase the player's identity.
**What to avoid:** forced resets that invalidate embodied work; opaque formulas; offline gains that trivialize active play; numbers so large they lose meaning.

**Go beyond:** *Diegetic prestige.* The player does not "reset the universe"; they **file a charter** and sell/lease the depleted claim to their own corporation. The old factory remains in the world as an AI-run background operation (limited output, visible from orbit), while the player starts a new claim with permanent licenses and a blueprint library. Progress is **accumulated infrastructure**, not a number.

---

## 11. Cross-cutting lessons

### 11.1 What every successful game does
1. **One legible core verb.** Mine, build, cut, salvage, optimize — the player can explain it in one sentence.
2. **A visible growth curve.** The factory/base/ship visibly changes in the first hour.
3. **A rhythm of expansion and consolidation.** Build → bottleneck → rebuild → unlock.
4. **QoL as content.** Blueprints, statistics, copy-paste, and remote management are not optional at scale.
5. **A reason to care.** Story, satire, survival, or the sheer beauty of the machine.

### 11.2 Where they fail
1. **Feature sprawl** (Astro Colony): too many systems, none polished.
2. **Onboarding debt** (ΔV, Astro Colony, Hellion): the game is great after 5 hours, but players don't stay.
3. **Performance collapse** (Satisfactory late-game, Space Engineers): the fantasy dies when the framerate does.
4. **Repetition without evolution** (Astronomics, Mining Mechs): the verb never changes.
5. **Prestige betrayal** (idle games): resetting invalidates the player's attachment.
6. **Combat dilution** (DSP Dark Fog, Satisfactory): combat that is neither deep nor optional-feeling distracts from the core.

### 11.3 Transfer matrix

| Proven pattern | Industeroids adaptation | Validation |
|---|---|---|
| Factorio throughput arithmetic | Belts/pipes with visible rates; in-game ratio planner; physical length/mass | Prototype: can a player calculate a 3-machine chain in <60 s? |
| Satisfactory build grammar | Holograms, snapping, nudging, zoop, blueprint stamps; first-person | Playtest: place a 10-machine line in <3 min |
| DSP logistics stations | Supply/demand stations anchored to asteroids; physical drone routes | Simulate 50 stations without UI overload |
| DRG room templates | Procedural asteroid macro-shape + authored vugs | Generate 100 asteroids; are 80% navigable and distinct? |
| Shipbreaker mass | Mass budgets, inertia, structural stress, tethers | Prototype: removing ore visibly changes spin/route |
| ΔV physical tone | Assisted Newtonian flight; orbital windows; instrumentation UI | Playtest: non-pilots can dock in <2 min |
| Astronomics claim windows | Orbital windows + thruster-extendable claims | Is the timer a decision, not a stress source? |
| Astro Colony mobile base | Multi-stage rig that consumes a rock and moves on | Is moving a factory a meaningful project, not a menu? |
| Incremental prestige | Charter system that preserves old claims as AI-run nodes | Do players want to prestige, or feel forced? |

---

## 12. References

- Factorio wiki: [Transport belts/Physics](https://wiki.factorio.com/Transport_belts/Physics), [Space platform](https://wiki.factorio.com/Space_platform), [Quality](https://wiki.factorio.com/Quality). Factorio is (c) Wube Software.
- Satisfactory wiki: [Conveyor Belt](https://satisfactory.wiki.gg/wiki/Conveyor_Belt), [Miner](https://satisfactory.wiki.gg/wiki/Miner), [Clock speed](https://satisfactory.wiki.gg/wiki/Clock_speed). Satisfactory is (c) Coffee Stain Studios. IGN review (2024) for performance caveats.
- Dyson Sphere Program wiki: [Conveyor Belts](https://dsp-wiki.com/Conveyor_Belts), [Planetary Logistics Station](https://dsp-wiki.com/Planetary_Logistics_Station), [Interstellar Logistics Station](https://dsp-wiki.com/Interstellar_Logistics_Station). DSP is (c) Youthcat Studio.
- Ghost Ship Games, "Cave generation in Deep Rock Galactic" (Steam news, 2024) and the 2017 procedural generation dev blog; DRG wiki [Missions](https://deeprockgalactic.wiki.gg/wiki/Missions), [Weapon Overclocks](https://deeprockgalactic.wiki.gg/wiki/Weapon_Overclocks).
- Hardspace: Shipbreaker: Richard Harrison, "How to Dissect an Exploding Spaceship" (GDC Summer 2020); Rock Paper Shotgun, "How Hardspace: Shipbreaker's devs made spaceships you can cut anywhere" (2020); Shipbreaker wiki (grapple/tethers).
- ΔV: Rings of Saturn: PC Gamer (2023) and store/community documentation; Kodera Software.
- Astronomics: Beebom review (2025), PC Gamer preview (2025), official site; SteamSpy/Steam snapshot in `data/market/`.
- Astro Colony: Game8 review (2026), Steam community feedback (2024), official site; SteamSpy snapshot.
- Idle game math: Anthony Pecorella / Kongregate, "The Math of Idle Games" parts I–III (Game Developer); Eric Guan, "Idle Game Design Principles."
- Market data: `data/market/comparables.json`, generated by `tools/market/steam_snapshot.py` (Steam Store API + SteamSpy, 2026-11-24).
- Wiki-derived content data: `data/wiki/*.json`, generated by `tools/wiki/*_dataset.py`; see `docs/research/04-data-benchmarks.md`.

*All trademarks belong to their respective owners. This document contains analysis and derived statistics, not copied game content.*
