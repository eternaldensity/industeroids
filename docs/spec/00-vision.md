# 00 — Vision

**Document status:** Aligned with completed Vertical Slice (v0.2)
**Version:** 0.2 (Post-Vertical-Slice Revision)
**Owner:** Design direction
**Related:** `01-core-loop.md`, `02-world-and-asteroids.md`, `03-mining-and-construction.md`, `../vertical_slice.md`

---

## 1. High concept

**INDUSTEROIDS** is a first-person asteroid mining and factory-building game set in a shattered moon belt. You are an independent rockhound with a debt, a drill, and a Class-D seed rig. Carve into finite, rotating asteroids; anchor machines into the rock; refine ore; automate production; and decide what happens when the rock runs out.

> **The rock is the factory. The factory has mass.**

It is *Satisfactory*'s embodiment, *Factorio*'s automation integrity, *Deep Rock Galactic*'s destructible rock, and *Hardspace: Shipbreaker*'s physical consequence — inside a world where every tonne you remove changes the place you are standing.

---

## 2. Elevator pitch

> In the Vesper Reach, a shattered moon has scattered its core across a gas giant's orbit. You are one of thousands of licensed prospectors carving a living out of the debris. Your seed rig can drill, smelt, and print; your claim is finite; your debt is not. Build a factory inside an asteroid, mine it hollow, and turn the wreck into a permanent holding — or abandon it and chase a richer rock. Every claim is a decision. Every charter is a legacy.

**Tagline:** *A rock. A rig. A reason.*

---

## 3. Player fantasy

### 3.1 The fantasy in one sentence
> "I turn dead rocks into working factories, and I can feel the rock change as I do it."

### 3.2 Fantasy decomposition
| Need | How Industeroids satisfies it |
|---|---|
| **Competence** | Tools have clear numbers; the scanner tells the truth; a well-planned cut or production line works |
| **Ownership** | You place every machine, route every belt, light every room; the base is yours to name and photograph |
| **Consequence** | Ore is finite; mass shifts; structures strain; the market reacts; factions remember |
| **Discovery** | Procedural asteroids with authored vugs, derelicts, precursor ruins, and anomalies |
| **Legacy** | Depleted claims become charters, holdings, and permanent infrastructure visible in the belt |
| **Companionship** | 1–4 player co-op with emergent industrial roles and shared blueprints |

### 3.3 The Progression & Power Fantasy Ladder
Progression is structured so the **first 30 minutes on a starter shelf** is a miniature, playable mirror of the **entire 60-hour campaign**. Every rung solves a physical friction from the rung below while expanding the player's spatial scale:

| Rung | Scale & Timeframe | Identity | What Changed in How You Play |
|---:|---|---|---|
| **0. Scratch** | First 5 min (Starter Shelf) | *Debtor with a Drill* | Hand-drill (`3.5 m`, Mk I) against rock hardness; vacuum physical drops; vent stray basalt/regolith from your `200 u` suit pack; hand-feed `10 iron` into the starter furnace. |
| **1. Blaster & Fluxer** | 5–15 min (Outcrop Scale) | *Resourceful Prospector* | Sell partial ingot lots via Terminal SpinBox (`5 cr/u`); buy Demolition Charges (`10 cr`, `G`/`H` 4 m craters) and Drill Mk II (`50 cr`, `5.0 m` reach, `2×` speed); combine iron + volatile ice into **Steel** (`12 cr/u`). |
| **2. Rigger** | 15–35 min (Shelf Factory) | *First Automator* | Anchor a Generator (`80 cr`, `16 m` power field), Mining Rig (`70 cr`, auto-filters waste rock), Pull-Belts (`10 cr`), and Fabricator (`90 cr`) across uneven rock using auto-extruded plinths; deliver `6 steel beams` for the **`+400 cr` Charter Contract**. |
| **3. Excavator** | 1–4 h (Asteroid Interior) | *Subterranean Builder* | Carve load-bearing interior rooms; replace direct smelting with Crushers, Arc Furnaces, and Rock Sintering (turning waste basalt into concrete plinths & spin ballast); manage radiator heat and spin acceleration (`ω' = Iω/I'`). |
| **4. Industrialist** | 4–15 h (Multi-Claim Sector) | *Automation Architect* | Run fission-powered, heat-pumped refineries unattended; deploy physical drone swarms; file your first depleted rock as an AI-run **Holding** (`5–10%` passive output) and stamp saved `32³` blueprints onto a Class-B claim. |
| **5. Magnate** | 15–40 h (Belt Logistics) | *Orbital Operator* | Command modular shuttles, 20,000 u haulers, and 5 MW orbital mass drivers across Keplerian transfer windows; navigate faction politics (Meridian, Freehold, Lyceum, Rustworks); tow whole asteroids with tugs. |
| **6. Architect** | 40–80 h+ (Nyx Core) | *Shaper of the Reach* | Harvest He-3 and Vesperite; assemble the belt-scale **Foundry Ring** from multi-charter payloads; choose whether to **Ignite**, **Seal**, or **Sell** the Nyx Engine—then carry your doctrines and holdings into the Endless Belt. |

---

## 4. Setting

### 4.1 The Vesper Reach
Two hundred years ago, the moon **Nyx** shattered. The official story is a tidal catastrophe. The truth is worse: Nyx was an engine, and it failed. Its debris formed the **Vesper Reach**, a belt of ice, metal, and impossible alloys orbiting the gas giant **Erebus**. The **Belt Assay Authority (BAA)** licenses claims, the **Meridian Combine** buys everything, the **Freehold Union** keeps independents alive, the **Lyceum** wants the truth preserved, and **Rustworks** sells to anyone with credits.

The player arrives with a **Class-D seed rig**, a lien held by Meridian, and a license that expires in 90 days. The campaign is the story of what they build before the lien comes due — and what they find in the rock.

### 4.2 Tone
- **Blue-collar sci-fi.** Used-future, visible welds, hazard stripes, warm work lights against cold vacuum.
- **Dry, not grim.** Corporate satire, radio banter, competence porn. Think *The Expanse*'s texture, *DRG*'s camaraderie, *Satisfactory*'s absurd productivity.
- **Scale without nihilism.** The belt is dangerous, but the player is competent. Failure is usually recoverable, expensive, and instructive.
- **Mystery with restraint.** Precursor ruins are environmental storytelling, not a lore dump. The final choice is about industry, not chosen-one prophecy.

### 4.3 Factions
| Faction | Fantasy | Gameplay role | Relationship to player |
|---|---|---|---|
| **Meridian Combine** | Efficiency, scale, ownership | Largest buyer; equipment licenses; buyout offers | Starts as lien holder; can become partner or rival |
| **Freehold Union** | Mutual aid, independence | Co-op contracts; shared blueprints; mutual defense | Natural ally of small operators |
| **The Lyceum** | Knowledge, preservation | Research contracts; anomaly analysis; precursor tech | Gates exotic tech and the "seal" ending |
| **Rustworks** | Scavenging, black market | Cheap gear; illegal modifications; pirate contracts | Risky shortcuts; can betray |

Reputation is a resource (−100 to +100 per faction) that affects prices, licenses, contract access, and story branches. It is not a morality meter; all factions are useful and flawed.

### 4.4 Story arc (four acts)
- **Act I — Claimfall:** learn the loop, establish a first outpost, discover a precursor fragment in a routine claim. Meridian takes interest.
- **Act II — The Cold Forge:** expand to a second sector, choose a faction patron, uncover evidence that Nyx was engineered. The belt's economy destabilizes.
- **Act III — The Grid:** build orbital infrastructure, face a claim war, decide whether to share or monopolize the discovery.
- **Act IV — The Foundry Ring:** build a belt-scale structure that can **Ignite** the Nyx engine (move the belt), **Seal** it (preserve the Reach), or **Sell** it (Meridian ending). The sandbox continues after the choice.

Story delivery: 12 authored story contracts, 30+ audio logs, radio chatter, environmental tableaux, and faction hub conversations. No mandatory cutscenes longer than 60 seconds; all story content is skippable and replayable.

---

## 5. Pillars and anti-pillars

### 5.1 Pillars
1. **The rock is the factory.** One volumetric world for mining and construction.
2. **Mass has meaning.** Extraction changes inertia, spin, structure, and logistics.
3. **Industry you can walk through.** Machines have bodies, ports, heat, noise, and maintenance access.
4. **Finite claims, lasting charters.** Depletion drives the campaign; prestige preserves legacy.
5. **The belt is a place.** Orbits, traffic, factions, weather, and history.
6. **Automation without alienation.** Manual play is viable; automation is earned; QoL is deep.
7. **Solo or crew.** 1–4 co-op with emergent industrial roles.
8. **Buildable, moddable, performant.** Data-driven, benchmarked, and extensible.

### 5.2 Anti-pillars
- No hunger/thirst/sleep survival micromanagement.
- No infinite ore in the core economy.
- No full Newtonian flight sim by default.
- No RTS combat layer or PvP at launch.
- No forced prestige reset.
- No abstract menu-only factory.
- No 500-recipe content bloat at launch.
- No always-online requirement.
- No generative-AI shipping assets without a human art pass.

---

## 6. Modes

| Mode | Description | Target |
|---|---|---|
| **Campaign** | 4 acts, 8 charters, 6 sectors, Foundry Ring endgame; guided but systemic | 40–80 h |
| **Free Claim** | Custom seed, sector, difficulty, asteroid richness; all tech or progression | Endless |
| **Co-op** | 1–4 players in any mode; host-authoritative; drop-in/out | Launch |
| **Creative** | Unlimited resources, all blueprints, no hazards; blueprint testing | Launch |
| **Challenge Contracts** | Weekly seeded claims with modifiers and leaderboards | Post-launch |
| **Endless Belt** | Post-campaign procedural sectors, escalating contracts, anomalies | Post-launch / included |

No PvP, no battle royale, no live-service season pass. Cosmetic DLC and expansions are possible; the core game is complete at launch.

---

## 7. Differentiators

1. **Carve-to-build continuum** — the hole is the room; no mode switch.
2. **No "world down" (radial embodiment)** — you walk all the way around a 3D rock via parallel-transported local gravity; machines anchor perpendicular to whichever face you target and extrude structural plinths into uneven stone.
3. **Mass budget & angular momentum** — extraction changes `I` and `ω = L/I` in real time, visibly accelerating spin, shifting structure, and altering route timing.
4. **Physical extraction & waste friction** — hardness-timed drilling and remote-detonated demolition charges burst rock into physical, magnetized pickups—including inert basalt and regolith that clog your suit cargo unless you filter, process, or jettison them into vacuum.
5. **Processed-only charter economy** — the Belt Assay Authority refuses raw ore and loose rock; every credit and contract requires on-site refining and fabrication.
6. **Finite claims & diegetic prestige** — depletion is the campaign engine; old factories persist as AI-run holdings on the belt map.
7. **Structural integrity & vug breach** — load-bearing mining, arch pillars, and pressurized interior cavities.
8. **Heat in vacuum** — radiators and coolant as first-class factory constraints.
9. **Orbital logistics** — windows, drift, and transfer planning.
10. **Deterministic material quality** — ore composition, flux chemistry (such as volatile ice fluxing iron into steel), and fabrication precision, never RNG rolls.

---

## 7.5 Sensory North Star ("The Juice Charter")

An industrial game in vacuum lives or dies on **tactile feedback**. Every verb in Industeroids is engineered around four sensory laws established and proven during the vertical slice:

1. **Conduction over Air:** Vacuum is silent, so sound travels through **contact**. You hear the low-pass sub-bass thrum of your drill bit through your suit frame, the metallic clank of mag-boots locking onto hematite, and the muffled seismic thump of a remote demolition charge conducted through the rock beneath your boots.
2. **Light Tells the State:** A player should read a factory floor from 30 m away without text labels:
   - *Sub-surface veins* carry a faint mineral tint in raw rock and flare emissive rust-orange (iron) or cyan-blue (ice) when swept by the `Q` scanner wave.
   - *Furnace grates* breathe from a 0.5× idle ember to a 1.9× white-orange roar as the 6–12 s smelt cycle peaks.
   - *Fabricator rotors* spin at a lazy 0.2 rad/s idle hum and accelerate to a 2.4 rad/s blur with weld sparks under load.
   - *Build holograms* communicate three states immediately: **Emerald Green** (valid & affordable), **Amber** (valid footprint, insufficient credits/materials), **Crimson** (blocked geometry).
3. **Physicality of Matter:** Voxels never vanish into an abstract counter. Breaking a voxel ejects glowing, tumbling mineral chunks that hang in microgravity before curving into your suit's 4.5 m magnetic collector with a rising pitch chord. If your 200 u cargo pack is full, chunks bounce off your boots and remain floating on the surface until you smelt, sell, or vent waste rock into space.
4. **Zero-Text Clutter Discipline:** Every machine has a compact floating nameplate (`Furnace [64%]`), which **automatically hides and yields** to a full diagnostic card the instant your reticle aims at the machine—ensuring 3D world telemetry never overlaps or obscures the action.

---

## 8. Audience and positioning

### 8.1 Primary audience
- **Factory optimizers** (Factorio, Satisfactory, DSP) who want a new constraint set.
- **Immersive builders** (Satisfactory, Subnautica, Planet Crafter) who want a place to inhabit.
- **Mining/progression players** (DRG, Hydroneer, SteamWorld Dig) who want a strong verb and a reason to go deeper.
- **Co-op groups** looking for a long-tail building game.

### 8.2 Secondary audience
- Space-sandbox roleplayers (Space Engineers, Elite) who want a grounded industrial fantasy.
- Incremental players who enjoy the charter meta and offline progress.
- Streamers who want emergent physics/structure stories.

### 8.3 Anti-audience
- Players who want a pure shooter or PvP game.
- Players who want a pure idle game with no spatial reasoning.
- Players who refuse first-person 3D controls.
- Players on very low-end hardware at 4K.

### 8.4 Positioning statement
> For players who love factory games but want the world to push back, **Industeroids** is the first-person asteroid industry game where the ore is the terrain, the terrain is the factory floor, and the factory has mass.

---

## 9. Commercial targets

| Metric | Target | Notes |
|---|---|---|
| Price | $29.99 | Early Access at $24.99 if needed; 1.0 at $29.99 |
| Launch owners | 250k–1.5M | Based on Satisfactory/DSP/Astro Colony comparables |
| Upside | 3M+ | If the "carve + build + mass" trailer moment breaks out |
| Review target | 85%+ positive | Polish and onboarding are the gates |
| Session length | 30–120 min | Short-session respect; time acceleration |
| Campaign length | 40–80 h | 8 charters × 5–10 h |
| Long tail | 200+ h | Endless belt, blueprints, co-op, mods |
| Platforms | Windows/Linux, Steam Deck Verified | PC first |
| Localization | EN, DE, FR, ES, PT-BR, RU, ZH-Hans, JA, KO | At launch or shortly after |

---

## 10. Success criteria

### 10.1 Player experience
- 80% of first-time players build a working machine in a carved room within 30 minutes.
- 70% of players automate a full chain (ore → component) within 2 hours.
- 60% of players complete a first charter (deplete or convert a claim) within 8 hours.
- 40% of players try co-op.
- "I can feel the mass change" is a top-3 positive review theme.

### 10.2 Technical
- 1080p/60 on GTX 1060 / RX 580; 1440p/60 on RTX 3060.
- 8 detailed asteroids + 150 machines + 10k belt items at 60 fps.
- Save/load <5 s for a 100-hour save.
- 4-player co-op stable for 4-hour sessions.
- Crash-free rate >99.5%.

### 10.3 Production
- Vertical slice in 6–9 months.
- 1.0 in 24 months with a team of 8–12.
- Mod API and Workshop at 1.0.
- No mandatory crunch; content complete 8 weeks before launch.

---

## 11. What this game is not

- It is not a realistic orbital mechanics simulator. It uses orbital *planning* and assisted flight.
- It is not a survival game. Oxygen and power are environmental constraints, not meters to feed.
- It is not a combat game. Combat is self-defense and optional hazard.
- It is not a live-service game. No battle pass, no daily chores, no always-online.
- It is not a Factorio clone in 3D. The rock, the mass, and the finite claim are the point.
- It is not a story-first game. The systems are the story; narrative frames them.

---

## 12. Open questions for later chapters

- How much structural simulation is legible without becoming a chore? (Ch. 03)
- What is the exact voxel resolution/performance tradeoff? (Ch. 02, 09)
- How does co-op share authority over voxel edits and factory state? (Ch. 09)
- How large can a claim get before navigation becomes tedious? (Ch. 02)
- What is the minimum heat model that still feels meaningful? (Ch. 04)
- How do we make the charter choice emotionally satisfying rather than a menu? (Ch. 06)

*Next: `01-core-loop.md`.*
