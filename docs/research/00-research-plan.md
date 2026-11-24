# Industeroids — Research & Specification Plan

**Status:** Stage 0 — plan committed before research begins
**Date:** 2026-11-24
**Authors:** Design research group
**Target:** A detailed, implementation-ready game specification for *Industeroids*, an ambitious 3D first-person asteroid mining, factory-building, and space-logistics game.

---

## 1. Purpose

This repository contains the research corpus, data tooling, and design specification for **Industeroids**: a first-person, fully destructible asteroid mining and automated industry game built in **Godot 4.x**, with content authored in **Blender** and concept/texture support from **ComfyUI**.

The specification must be:

1. **Grounded** — every major design decision should be traceable to a proven mechanic, a documented failure mode in a comparable game, or an explicit design hypothesis with a validation plan.
2. **Buildable** — concrete systems, numbers, schemas, performance budgets, and milestones, not marketing prose.
3. **Ambitious but staged** — a vertical slice that proves the fantasy, then scalable systems that support hundreds of hours.
4. **Differentiated** — a clear answer to "why this instead of Factorio, Satisfactory, Deep Rock Galactic, or ΔV?"

This document is the plan for producing that specification. Research artifacts and spec chapters are committed as they are completed.

---

## 2. Design thesis (initial, to be tested)

> **The asteroid is the factory.** Industeroids is a first-person industrial game where players carve, anchor, and automate directly inside finite, rotating, physically simulated asteroids. Every tonne removed changes the rock's mass, balance, and drift. Players must continuously choose between consuming a claim, converting it into a permanent orbital facility, or abandoning it for richer ground — while an incremental "charter" meta-layer turns each depleted belt into permanent industrial capability.

Initial pillars to validate during research:

- **P1. Dig anywhere, build anywhere.** Unified carving and construction on a shared spatial representation; no mine/floor dichotomy.
- **P2. Mass is a mechanic.** Extraction changes inertia, spin, structural stress, and transport costs. Moving the factory has a price.
- **P3. Machines have bodies.** Physical item flow, thermal/power networks, and maintenance that can be seen and touched in first person.
- **P4. Finite claims, infinite industry.** Asteroids deplete; the response is logistics, specialization, and prestige — not infinite ore patches.
- **P5. The belt is a place.** Rivals, regulation, hazards, anomalies, and a living market make the solar system a setting, not a menu.
- **P6. Automation is earned, embodiment is preserved.** Manual play is always viable and often optimal locally; automation removes drudgery, not agency.

---

## 3. Research questions

### 3.1 Market and fantasy
- RQ1. Which games already deliver "first-person asteroid mining + factory building," and where do they stop?
- RQ2. What fantasies do mining, automation, and space-sim audiences buy, and where do those fantasies conflict?
- RQ3. What is the minimum feature set that reads as "factory game" vs. "mining game" vs. "space sim" in trailers and store copy?
- RQ4. Which niche is underserved: embodied factory building in space, physically simulated asteroid mining, or incremental mining with persistent industry?

### 3.2 Mechanics and systems
- RQ5. How do successful factory games structure belts, logistics, power, fluids, ratios, and blueprints? What are their throughput and complexity curves?
- RQ6. How do destructible-terrain games represent, render, network, and persist voxel/SDF damage at scale?
- RQ7. How do zero-g and rotating-frame games handle movement, anchoring, mass, and object manipulation without nausea or frustration?
- RQ8. How do mining games pace depletion, prospecting, tool upgrades, and "the next rock"?
- RQ9. How do incremental games use prestige, offline progress, and exponential curves without invalidating embodied play?
- RQ10. How do space builders handle scale (metres to kilometres), floating origin, orbital motion, and multiplayer authority?
- RQ11. What makes co-op factory games work (roles, shared blueprints, permissions, save ownership)?
- RQ12. Which quality-of-life systems are non-negotiable in 2026 (blueprints, ghost placement, undo, copy-paste, remote logistics, statistics, ratio calculators)?

### 3.3 Production and technology
- RQ13. What is the right Godot 4.x architecture for large, destructible, persistent worlds?
- RQ14. What can be authored efficiently in Blender, and what must be procedural or GPU-driven?
- RQ15. Where can ComfyUI realistically accelerate production (concept art, texture seeding, decals, UI icons, marketing) without creating legal or stylistic risk?
- RQ16. What data can be extracted from community wikis to benchmark content volume, recipe complexity, and balance targets?
- RQ17. What are the biggest schedule, scope, and technical risks, and what are the kill criteria?

---

## 4. Scope of the research

### 4.1 Game clusters and candidate titles

**Factory building / automation (first- and third-person)**
- Factorio (incl. Space Age), Satisfactory, Dyson Sphere Program, shapez 2, Foundry, Techtonica, Captain of Industry, Mindustry, Infinifactory, Scrap Mechanic, Desynced, Automachef, Production Line, Little Big Workshop, Oxygen Not Included, Stationeers, RimWorld (management adjacency).

**Asteroid mining / space mining**
- ΔV: Rings of Saturn, Hardspace: Shipbreaker, Elite Dangerous (mining), EVE Online (belt/ice/moon mining), Star Citizen (FPS/ROC/Prospector mining), No Man's Sky (asteroid mining), Deep Rock Galactic, Asteroid Mining Corporation, Astronomics, Astro Miner, Motherload, SteamWorld Dig, Dome Keeper, Wall World, Hydroneer, Gold Rush: The Game, Breathedge, Osiris: New Dawn, Hellion.

**Space building / survival / colony**
- Space Engineers, Astroneer, Empyrion, Avorion, Space Haven, Stardeus, Cosmoteer, Reassembly, Astro Colony, The Planet Crafter, Subnautica (adjacency), Starfield (outpost adjacency), Keplerth? — verify.

**Mining incremental / idle**
- Idle Miner Tycoon, Mr. Mine, Super Mining Mechs, Idle Mining Empire, Clicker/Idle genre references (Cookie Clicker, Egg Inc., Clicker Heroes, Realm Grinder, NGU Idle, Antimatter Dimensions, Unnamed Space Idle), Deep Rock Galactic: Survivor (adjacent auto-shooter progression).

**Hybrid / emerging**
- Factorio: Space Age space platforms, Foundry, Astro Colony, Astronomics, The Riftbreaker (action + base building), Outpost: Infinity Siege, Voxile, Lucid Blocks, Astromine (voxel survival), Starlathe (verify), Unsettled (co-op survival).

Titles are verified and expanded during Stage 1; anything unverifiable is dropped from the matrix.

### 4.2 Dimensions for the comparative matrix
For each title: release/status, perspective, world representation (voxel/SDF/heightmap/grid), destructibility, mining verbs, automation depth, logistics model, power/fluids/heat, base mobility, depletion model, progression meta, combat, co-op, modding, session length, price, review signal, standout innovation, documented weakness.

### 4.3 Data extraction targets
- Recipe graphs and item/building counts (Factorio, Satisfactory, Dyson Sphere Program) for content-volume benchmarks.
- Machine footprints, belt speeds, module effects, power curves where structured data exists.
- Wiki page taxonomies and infobox fields to design our own data schema.
- Review themes from store pages, critic pieces, and community discussions (qualitative coding, not scraped en masse).

---

## 5. Method

### 5.1 Evidence hierarchy
1. **Primary:** official dev blogs/postmortems, GDC talks, patch notes, game wikis, store pages, direct gameplay footage.
2. **Secondary:** critic reviews, long-form analysis, community guides, wiki-derived datasets.
3. **Tertiary:** forum/Reddit sentiment — used only to generate hypotheses, never as sole support.

Every claim in the research docs gets a source link or is labelled as a design inference.

### 5.2 Comparative teardown template
Each game gets a one- to two-page teardown with: fantasy, core loop, verbs, systems, economies, progression, UX, tech notes, what to borrow, what to avoid, and one "go beyond" idea.

### 5.3 Wiki data tooling
Build Python tools under `tools/wiki/`:
- A rate-limited, cached MediaWiki API client with a proper User-Agent.
- Extractors for wikitext infoboxes, tables, and recipe templates.
- A normalizer that emits JSON + CSV under `data/`.
- Analysis scripts that compute content-volume and recipe-graph metrics.
- A provenance manifest (source URL, revision ID, timestamp, license note).
Raw dumps are kept small or gitignored; derived, attributed summaries are committed.

### 5.4 Synthesis
- Affinity mapping of mechanics → player experience → design risk.
- Opportunity matrix: proven mechanic × our twist × validation method.
- Explicit non-goals to protect scope.
- A "steal / subvert / avoid" list for each reference cluster.

### 5.5 Specification structure
The final spec is split into committed chapters (see §8), each with requirements, numbers, schemas, acceptance criteria, and open questions. A living index links everything.

---

## 6. Deliverables

| ID | Deliverable | Format |
|---|---|---|
| D1 | Research plan (this document) | `docs/research/00-research-plan.md` |
| D2 | Market landscape and comparables matrix | `docs/research/01-market-landscape.md` |
| D3 | Mechanics teardowns by cluster | `docs/research/02-teardowns-*.md` |
| D4 | Design lessons: steal / subvert / avoid | `docs/research/03-design-lessons.md` |
| D5 | Wiki extraction tooling | `tools/wiki/*.py` |
| D6 | Derived datasets and benchmark report | `data/`, `docs/research/04-data-benchmarks.md` |
| D7 | Game specification, chapters 00–10 | `docs/spec/` |
| D8 | Implementation roadmap and risk register | `docs/spec/09-roadmap.md`, `docs/spec/10-risks.md` |
| D9 | Glossary, references, and index | `docs/spec/99-references.md`, `README.md` |

---

## 7. Work stages and commit protocol

Each stage ends with a focused commit; large stages may use multiple commits (research note → synthesis → spec chapter). Commit messages use `stage-N: <verb> <artifact>`.

- **Stage 0 — Foundation (this commit).** Repo init, README, research plan, directory skeleton.
- **Stage 1 — Market landscape.** Comparables matrix, positioning map, audience analysis. Commit.
- **Stage 2 — Mechanics teardowns.** Cluster-by-cluster teardowns and "go beyond" notes. Commit per cluster or one consolidated commit.
- **Stage 3 — Wiki tooling and data.** Python client/extractors, tests, sample pulls, benchmark report. Commit code and data separately if large.
- **Stage 4 — Design synthesis.** Pillars, core loop, opportunity matrix, non-goals, originality audit. Commit.
- **Stage 5 — Spec: vision and game design.** Chapters 00–03 (vision, pillars, loop, world, mining). Commit.
- **Stage 6 — Spec: industry and progression.** Chapters 04–06 (factory, logistics, economy, progression, incremental meta). Commit.
- **Stage 7 — Spec: experience and content.** Chapters 07–08 (UX/UI, art, audio, narrative, co-op, modding, accessibility, content plan). Commit.
- **Stage 8 — Spec: technology and production.** Chapters 09–11 (Godot architecture, Blender/ComfyUI pipeline, performance, roadmap, risks, acceptance criteria). Commit.
- **Stage 9 — Review pass.** Consistency, numbers audit, link check, glossary, README index, final commit.

**Definition of done for the spec:** a competent Godot team can derive an MVP backlog without asking "what did they mean?", all numbers are either specified or flagged as tunable, every major system has acceptance criteria, and every borrowed mechanic has a stated twist.

---

## 8. Planned specification chapters

- `00-vision.md` — high concept, fantasy, audience, pillars, anti-pillars, pitch.
- `01-core-loop.md` — minute/hour/session/campaign loops, modes, fail states, pacing.
- `02-world-and-asteroids.md` — belt generation, asteroid representation, orbital motion, biomes, depletion, anomalies.
- `03-mining-and-construction.md` — tools, carving, anchoring, structural integrity, mass/inertia, building placement.
- `04-industry.md` — recipes, machines, power, heat, fluids, throughput, ratios, quality, byproducts.
- `05-logistics.md` — belts, pipes, drones, ships, stations, routes, traffic, storage, remote operation.
- `06-progression-and-economy.md` — tech tree, contracts, market, licenses, charter/prestige, offline progress.
- `07-experience.md` — controls, UI/UX, onboarding, accessibility, audio, art direction, narrative, co-op, modding.
- `08-content-plan.md` — launch content matrix, biomes, machines, recipes, tools, enemies, events.
- `09-technology.md` — Godot architecture, data schemas, save format, multiplayer, performance budgets, test strategy.
- `10-production.md` — Blender/ComfyUI pipelines, tooling, roadmap, staffing, risks, kill criteria.
- `99-references.md` — annotated sources, glossary, license notes.

---

## 9. Success criteria for the research

- At least **30 comparable titles** analysed, with **8–10 deep teardowns**.
- At least **3 wiki-derived datasets** with recipe/content statistics and provenance.
- A positioning statement that names the closest competitors and the specific differences.
- Every pillar supported by at least two external references or a prototype question.
- A documented list of at least **10 mechanics we deliberately will not build**.
- A vertical-slice definition that is achievable by a small team in **6–9 months**.

---

## 10. Risks to the research itself

- **Wiki drift / template complexity:** pin revisions; store raw wikitext samples; fail soft.
- **Survivorship bias:** include commercial failures and negative reviews, not just hits.
- **Feature tourism:** prioritize mechanics that survive contact with our pillars; cap the comparables list.
- **Scope inflation:** research feeds a staged spec with explicit non-goals and kill criteria.
- **Legal:** no copied assets, no wholesale wiki text; datasets are derived statistics with attribution and license notes.

---

## 11. Immediate next actions

1. Commit this plan.
2. Build the comparables matrix and positioning map (Stage 1).
3. Run wiki API probes and write the extraction tool (Stage 3 can start in parallel with teardowns).
4. Draft teardowns for Factorio, Satisfactory, DSP, DRG, Shipbreaker, ΔV, Astro Colony, and one incremental reference.
5. Synthesize into pillars, then write the spec chapters in dependency order.

*This plan is a living document; amendments are recorded in git history and summarized in the final references chapter.*
