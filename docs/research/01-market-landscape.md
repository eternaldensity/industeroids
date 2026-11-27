# Stage 1 — Market Landscape and Comparables

**Status:** Complete
**Data snapshot:** `data/market/comparables.json` (46 titles; Steam Store API + SteamSpy, fetched 2026-11-24)
**Companion tool:** `tools/market/steam_snapshot.py`

> **Data caveats.** SteamSpy owner bands and review counts are estimates with known biases (they miss non-Steam keys, undercount delisted/region-locked titles, and lag recent releases). Release dates reflect the current Steam listing, which is sometimes the 1.0 date rather than first Early Access. Use these numbers for order-of-magnitude market sizing, not accounting.

---

## 1. Executive summary

The market proves three things at once:

1. **First-person factory building is a mass-market fantasy.** Satisfactory (10–20M estimated owners, 91 Metacritic) is the clearest proof that embodiment + automation beats pure top-down abstraction for a large audience.
2. **Asteroid mining is a beloved verb but a thin genre.** Deep Rock Galactic (10–20M) and Hardspace: Shipbreaker (1–2M) succeed by wrapping mining/salvage in strong fantasy, physics, and mission structure. Pure mining sims (ΔV: 100–200k; Astronomics: 20–50k) remain niche.
3. **"Space + automation" is proven but under-executed.** Dyson Sphere Program (2–5M) shows demand; Astro Colony (50–100k after years in Early Access) shows that stacking conveyors, survival, colonists, and voxels without a sharp core loop does not automatically find an audience.

**The opening:** no breakout game lets a player stand *inside* a finite, physically simulated asteroid, carve it apart, anchor an industry into the hole, and watch extraction change the rock itself. Factorio is 2D and abstract; Satisfactory is planetary, static, and infinite; DSP is top-down and grid-bound; DRG is mission-based and not automated; Shipbreaker is salvage, not production; Astro Colony gestures at the idea but spreads itself thin.

Industeroids should therefore be positioned as:

> **Satisfactory's embodiment and scale, Factorio's automation integrity, Deep Rock's destructible rock, and ΔV's physical consequence — inside an asteroid that can be mined out from under you.**

The commercial target is a **premium PC title at $24.99–$29.99**, single-player plus 2–4 player co-op, with a 30–80 hour authored progression and a long-tail sandbox. The realistic launch band is **250k–1.5M units**; the upside case is a genre-defining 3M+ if the "mass matters" hook reads clearly in trailers and streams.

---

## 2. Market snapshot

### 2.1 Cluster totals (SteamSpy estimates)

| Cluster | Titles sampled | Estimated owner band (sum of midpoints) | Notable leaders | Read |
|---|---:|---:|---|---|
| Factory / automation | 12 | ~22–38M | Satisfactory, Factorio, DSP, shapez | Huge, concentrated at the top; mid-tier titles survive on differentiation |
| Mining / digging | 14 | ~24–35M | DRG, Dome Keeper, Hydroneer, Shipbreaker | Broad if action/roguelite; narrow if simulation |
| Space building / survival | 12 | ~18–30M | Astroneer, Space Engineers, No Man's Sky, Empyrion | Durable sandbox demand; polish and co-op decide winners |
| Hybrid / adjacent | 8 | ~15–25M | Subnautica, Planet Crafter, Riftbreaker, Starfield | "Build + explore + survive" is the mainstream formula |
| Mining incremental | 4 | ~2–4M | DRG: Survivor, Mining Mechs | Cheap, high-volume, low retention; useful as a meta-layer, weak as a sole identity |

*Totals overlap because titles sit in multiple clusters; they indicate scale, not a TAM.*

### 2.2 Selected comparables

| Title | Est. owners | Price | Perspective | Destructible world | Automation | Co-op | Why it matters |
|---|---:|---:|---|---|---|---|---|
| Satisfactory | 10–20M | $39.99 | 3D first-person | No | Deep | 4 | The embodiment benchmark; scale, verticality, conveyor spectacle |
| Factorio (+ Space Age) | 5–10M | $35 + DLC | 2D top-down | No | Very deep | 4 (MP) | The systems benchmark; ratios, circuits, space platforms, quality |
| Dyson Sphere Program | 2–5M | $19.99 | 3D top-down | No | Deep | No | Interstellar logistics and megastructure fantasy at low price |
| shapez 2 | 0.5–1M | $29.99 | 3D top-down | No | Deep/pure | No | Platform layers, blueprint-first design, no resource pressure |
| Deep Rock Galactic | 10–20M | $29.99 | 3D first-person | Yes (terrain) | None | 4 | Destructible caves, traversal, class roles, mission structure |
| Hardspace: Shipbreaker | 1–2M | $34.99 | 3D first-person | Yes (salvage) | None | No | Zero-g physics, mass, cutting, quota tension, narrative |
| ΔV: Rings of Saturn | 100–200k | $9.99 | 2D top-down | Yes (2D fracturing) | None | No | Hard-sci-fi mining, Newtonian movement, licenses, crew |
| Hydroneer | 1–2M | $14.99 | 3D first-person | Yes (dig) | Light | 4 | Physical mining + processing; proves the "dirt to product" fantasy |
| Astroneer | 2–5M | $29.99 | 3D third-person | Yes (terrain) | Light | 4 | Terrain deformation as play; approachable space survival |
| Space Engineers | 2–5M | $19.99 | 3D first/third | Yes (voxel) | Light/contraption | 16+ | Voxel asteroids, engineering, servers, modding |
| Astro Colony | 50–100k | $19.99 | 3D first-person | Yes (voxel) | Medium | 8 | The closest direct attempt; a cautionary tale about spread |
| The Planet Crafter | 1–2M | $23.99 | 3D first-person | No | Light | 4 | Terraforming progression; atmosphere and long-tail co-op |
| Subnautica | 5–10M | $29.99 | 3D first-person | No | None | No | Exploration + base building + dread; the "place" benchmark |
| Mining Mechs | 200–500k | ~$5 | 2D top-down | Yes (tile) | None | 4 | Cheap co-op mining loop; incremental pacing without depth |
| DRG: Survivor | 1–2M | ~$10 | 2D top-down | Yes (tile) | None | No | Proves the DRG IP + auto-shooter/incremental model |

Full rows in `data/market/comparables.csv` (46 titles, price, genres, owners, median playtime, tags).

---

## 3. What each cluster teaches

### 3.1 Factory builders

**Won by:** legible throughput, the "mall" (automated production of building materials), blueprints, ratio planning, power/fluid puzzles, and a sense of exponential scale. Factorio's Space Age added *quality*, *recycling*, and *space platforms* — vertical item upgrades and mobile factories — showing appetite for systems that complicate logistics without replacing it. Satisfactory won the embodiment prize: walking through a factory you built is the reward. DSP won the *scale* fantasy: planetary grids, orbital collectors, interstellar logistics, and a Dyson sphere as a visible goal. shapez 2 shows that removing resource scarcity and focusing purely on *throughput puzzles* can sustain a dedicated audience.

**Lost by:** opaque ratios, grind without QoL, weak onboarding, and performance collapse at scale. IGN's Satisfactory review praised the game but documented crashes and framerate drops in large factories; community discussion is saturated with layout/performance advice. Astro Colony's mediocre reception is a direct warning: "space + conveyors + survival + colonists + voxels" is not a hook; a *tight, readable* core loop is.

**Design implications:**
- Make item flow **visible from the player's eyes** (belts, pipes, drones), but provide **remote statistics and blueprints** so embodiment does not become busywork.
- Ship **ratio math in-game** (recipe trees, per-machine rates, power budgets) and a **blueprint/ghost/undo** suite from day one.
- Do not make the player manually feed machines after the first hour unless it is a deliberate, temporary constraint.
- Performance is a *design* constraint: budgets per machine and per network must be set before content scales.

### 3.2 Mining / digging games

**Won by:** a strong verb, immediate feedback (particles, sound, number pops), spatial discovery, and a reason to go deeper. DRG pairs destructible terrain with class traversal and co-op roles; Shipbreaker pairs cutting with mass and consequence; Hydroneer pairs digging with physical processing; Dome Keeper/Wall World pair digging with defense and escalation; SteamWorld Dig pairs digging with metroidvania upgrades. ΔV proves that *real physics* and a gritty economic frame can carry a niche mining sim, but also that the niche is small without action or automation.

**Lost by:** repetitive extraction with no change in verb, meaningless ore tiers, weak inventory pressure, and terrain systems that make navigation miserable. Hellion (200–500k, 22-minute median playtime) is a warning about survival complexity and onboarding; Osiris: New Dawn and Starfield's outposts illustrate the "wide but shallow" trap.

**Design implications:**
- The mining verb must **evolve** (hand drill → cutter → thermal lance → shaped charges → autonomous miners) and interact with the factory (feedstock shape, purity, byproducts).
- Destructibility must create **routes and architecture**, not just holes. Carving should be a design act.
- Ore should have **industrial identity** (conductive, volatile, refractory, radioactive) that dictates processing chains, not just price.

### 3.3 Space builders / survival

**Won by:** place, atmosphere, co-op, and a visible transformation of the world. Astroneer's terrain deformation is tactile and low-friction. Space Engineers sells engineering and modding. Planet Crafter sells a *before/after* planet. Subnautica sells dread and discovery. No Man's Sky recovered through years of free updates and now sells infinite exploration. Space Haven and Stardeus show demand for management in space but remain niche.

**Lost by:** jank, unreadable building, weak moment-to-moment feedback, and feature lists that do not cohere. Space sims are especially punished for poor controls and performance.

**Design implications:**
- Treat the asteroid belt as a **place with weather, traffic, and history**, not a level select.
- Provide **one readable base-building grammar** that works in gravity, microgravity, and spin.
- Co-op should be designed in from the start (shared blueprints, permissions, save ownership).

### 3.4 Mining incremental

**Won by:** fast early numbers, constant unlocks, offline progress, prestige, and low friction. Mining Mechs and DRG: Survivor show that a mining skin plus meta-progression can reach 1–2M players at a low price. Idle games prove the power of exponential curves and "one more upgrade."

**Lost by:** invalidating embodied play, opaque formulas, and grind walls. Pure incremental audiences tolerate abstraction; factory audiences do not. A prestige system that wipes the factory the player *walked through* is a betrayal unless it is diegetic, optional, and framed as expansion.

**Design implications:**
- Use incremental logic for the **charter meta-layer** (permanent licenses, automation doctrines, belt-wide upgrades, offline contracts) — not for the core extraction loop.
- Prestige should **preserve a trophy/blueprint** of the old claim and make the new start *faster*, not merely bigger.
- Offline progress must be **bounded, explainable, and capped by storage/logistics**, not a free money faucet.

---

## 4. Positioning

### 4.1 The two axes that matter

```
                     FULLY DESTRUCTIBLE / PHYSICAL
                                  ▲
            Deep Rock Galactic    │    ★ INDUSTEROIDS
            Hydroneer             │    (target)
            Space Engineers       │
            Astroneer             │
            Shipbreaker           │
                                  │
   ABSTRACT / MENU ───────────────┼─────────────── EMBODIED / FIRST-PERSON
                                  │
            Factorio              │    Satisfactory
            DSP                   │    Planet Crafter
            shapez 2              │    Subnautica
            Mining Mechs          │    Astro Colony
                                  ▼
                     STATIC / INFINITE WORLD
```

The target quadrant — **embodied + physically mutable** — is populated by action/salvage games and light automation, but not by a deep factory game. That is the whitespace.

A second useful axis is **automation depth vs. moment-to-moment physicality**:

```
   DEEP AUTOMATION
        ▲
        │   Factorio        DSP
        │        shapez 2
        │
        │            Satisfactory
        │
        │   ★ INDUSTEROIDS
        │
        │        Astro Colony     Hydroneer
        │   DRG                      Shipbreaker
        └────────────────────────────────────▶
             ABSTRACT              PHYSICAL / EMBODIED
```

### 4.2 Competitive matrix (condensed)

| Capability | Factorio | Satisfactory | DSP | DRG | Shipbreaker | ΔV | Astro Colony | Industeroids |
|---|---|---|---|---|---|---|---|---|
| First-person embodiment | – | ●●● | – | ●●● | ●●● | – | ●● | ●●● |
| Deep automation | ●●● | ●●● | ●●● | – | – | – | ●● | ●●● |
| Fully destructible world | – | – | – | ●● | ●● | ●● | ●● | ●●● |
| Physical mass/inertia | – | – | – | – | ●●● | ●●● | – | ●●● |
| Finite resource claims | – | – | – | ●● | ●● | ● | – | ●●● |
| Space logistics | ●● (SA) | – | ●●● | – | – | ● | ●● | ●●● |
| Co-op | ●● | ●●● | – | ●●● | – | – | ●● | ●●● |
| Incremental meta | – | – | – | ● | – | ● | – | ●● |
| Modding | ●●● | ●● | ● | ● | ● | ● | ● | ●● (target) |

Legend: ●●● best-in-class, ●● strong, ● emerging/partial, – absent.

### 4.3 Positioning statement

For **players who love factory games but want to feel the world resist them**, Industeroids is a **first-person asteroid mining and industry game** where **the ore is the terrain, the terrain is the factory floor, and the factory has mass**. Unlike Satisfactory, the world is finite and changes physically as you exploit it. Unlike Factorio/DSP, you experience production at human scale. Unlike DRG/Shipbreaker, extraction feeds a persistent, automatable industrial base. Unlike incremental mining games, progress is embodied and spatial, with prestige expressed as a permanent charter rather than a reset button.

---

## 5. Audience

### 5.1 Primary segments

| Segment | Motivation | What they need | Risk |
|---|---|---|---|
| **Factory optimizers** (Factorio/Satisfactory/DSP) | Mastery, efficiency, scale | Legible ratios, blueprints, statistics, deep logistics, mod support | They will bounce if the sim is shallow or the UI is slow |
| **Immersive builders** (Satisfactory, Subnautica, Planet Crafter) | Ownership, place, expression | Tactile building, beautiful spaces, photo mode, co-op | They will bounce if the world feels like a spreadsheet |
| **Miners / progression players** (DRG, Hydroneer, SteamWorld Dig) | Competence, discovery, "one more vein" | Strong verb, tool upgrades, secrets, payout feedback | They will bounce if mining becomes watching bars |
| **Space sandbox roleplayers** (Space Engineers, Elite, EVE) | Fantasy, systems, stories | Ship/rig customization, factions, market, danger | They will bounce if the world feels small or fake |

### 5.2 Secondary segments
- **Incremental players** — reachable via a demo/streamer loop and a generous free "charter" meta; do not let them dictate the core.
- **Co-op groups** — the multiplier on all of the above; design permissions and roles early.
- **Educators / engineering-curious** — a bonus audience for realistic power, heat, and orbital mechanics; provide an "assisted" mode.

### 5.3 Anti-audience (explicit)
- Players who want a pure combat shooter.
- Players who want a pure idle game with no spatial reasoning.
- Players who want a hand-authored narrative campaign with cutscenes every 20 minutes.
- Players who refuse first-person 3D controls.
- Players on integrated GPUs at 4K (target 1080p/30 on a 6-year-old mid-range GPU, 1440p/60 on a modern mid-range).

---

## 6. Commercial and design targets

| Dimension | Target | Rationale |
|---|---|---|
| Price | $24.99–$29.99 | Below Satisfactory, above niche sims; room for a $14.99–19.99 co-op "crew" bundle |
| Launch content | 30–80 h authored progression + endless belt | Factory audiences expect long tails; avoid "content island" |
| Co-op | 1–4 players, drop-in | Satisfactory/DRG prove co-op is a force multiplier |
| Modding | Data + Lua/GDScript mod API, Workshop | Factorio/Space Engineers show longevity |
| Performance | 1080p60 mid-range, 1440p60 recommended | Large factories and voxel destruction are the risk |
| Demo | 60–90 min vertical slice, save-compatible | Streamer-friendly; the "mass matters" moment must be in the first 20 min |
| Launch platforms | Windows/Linux (Steam), Steam Deck verified | Godot + Vulkan; Deck is a meaningful slice of factory audiences |

**Upside case:** the "asteroid is the factory" trailer moment (carving a hole, anchoring a refinery, the rock spinning up as you remove mass) is highly shareable. If the first 20 minutes deliver that, the game can transcend the niche.

---

## 7. Strategic conclusions

1. **Do not compete on raw automation depth at launch.** Factorio has a 10-year head start. Compete on *embodiment + physical consequence*, and reach "deep enough" with a focused recipe graph (~120–180 items, ~60–90 buildings) rather than 500.
2. **Do not make survival the second pillar.** Hunger/thirst/oxygen systems dilute the factory fantasy and create onboarding debt. Use environmental hazards and logistics as pressure instead.
3. **Do not ship an infinite ore map.** Finitude is the differentiator and the engine of the campaign. Make depletion dramatic, legible, and reversible through technology.
4. **Do not hide the factory behind menus.** The core UI is the world; screens are for planning, not for operating.
5. **Do not let co-op be a bolt-on.** Shared blueprints, permissions, and network-friendly simulation are architectural decisions, not features.
6. **Do not over-index on the incremental layer.** It is seasoning and long-tail, not the meal. The prestige moment must be a *choice*, not a forced reset.

---

## 8. Open questions for teardown (Stage 2)

- How exactly does Satisfactory keep first-person building fast at 100+ hours? (input grammar, holograms, nudging, blueprint size limits)
- What are Factorio Space Age's space-platform constraints and what do they teach about mobile factories?
- How does DRG's cave generator guarantee navigable, readable caves while remaining destructible?
- What are Shipbreaker's mass/force numbers and how does it prevent frustration?
- How does ΔV model ring physics and mining without becoming a spreadsheet?
- Where did Astro Colony's core loop lose focus? (reviews, refund patterns, median playtime)
- What do incremental players actually retain on — prestige cadence, offline gains, or unlock novelty?

*Next: Stage 2 teardowns, then Stage 3 wiki data.*
