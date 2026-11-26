# 10 — Production

**Status:** Aligned with completed Vertical Slice (v0.2)
**Version:** 0.2
**Depends on:** all previous chapters
**Feeds into:** `99-references.md`

---

## 1. Production philosophy

Industeroids is ambitious but not infinite. The production plan is built around **one proven loop, repeated with variation**:

- A vertical slice that proves carve → build → automate → mass on one asteroid.
- A content pipeline that scales via modular kits and data.
- A scope envelope that is enforced by a cut list.
- A team small enough to communicate, large enough to ship.

The project fails if it tries to be Factorio, Satisfactory, DRG, and Space Engineers at once. It succeeds if it is **the best version of one idea**: the asteroid is the factory.

---

## 2. Team

### 2.1 Core team (10–12 FTE)
| Role | Count | Responsibilities |
|---|---:|---|
| Creative director | 1 | Vision, pillars, design leadership, external |
| Technical director / lead engineer | 1 | Architecture, GDExtension (Rust/C++), performance, code review |
| Gameplay engineers | 2 | Player, tools, build, factory, logistics |
| Graphics/voxel engineer | 1 | Voxel meshing, rendering, LOD, shaders |
| Tools/backend engineer | 1 | Data pipeline, save, multiplayer, CI, mod API |
| Technical artist | 1 | Shaders, VFX, asset pipeline, performance |
| Environment/prop artists | 2 | Asteroid kits, machines, modules, props |
| Character/animator | 1 | Player, crew, animations, cinematics |
| Game designer/content | 1 | Recipes, tech, contracts, balance, playtests |
| Producer/QA | 1 | Schedule, milestones, testing, localization, cert |
| **Total** | **10–12** | |

### 2.2 Contractors
- Composer/sound designer (60–90 min score + SFX).
- Writer (story, contracts, codex; 3,000 VO lines).
- Voice actors (4 mains + barks).
- Localization vendor (9 languages).
- Marketing/community (part-time, 6 months before launch).
- Legal (IP, AI asset review, contracts).

### 2.3 Team principles
- One shared build per day; no long-lived branches.
- Design changes require a written decision log entry.
- Every feature has an owner and acceptance criteria.
- No crunch as a plan; contingency is in the schedule.
- Playtests weekly from vertical slice onward.

---

## 3. Schedule (24 months)

### 3.1 Phase overview
| Phase | Months | Goal | Gate |
|---|---|---|---|
| **Preproduction** | 0–3 | Prototype core loop, tech spikes, vertical slice plan | Carve/build/mass prototype playable; perf path validated |
| **Vertical slice** | 3–9 | One asteroid, 15 machines, 35 recipes, 2 h, 2-player co-op | H1/H2/H4 pass; 60 fps min spec; fun |
| **Alpha** | 9–15 | 3 sectors, 50 machines, 120 recipes, 4-player, save/load, mod API v1 | Content pipeline stable; co-op stable; no blocker bugs |
| **Beta** | 15–21 | Content complete: 6 sectors, 75 machines, 245 recipes, localization, polish | Feature complete; perf targets; cert-ready |
| **Launch** | 21–24 | Bugfix, balance, marketing, cert, 1.0 | 85%+ positive review target |

### 3.2 Detailed milestones

#### M0–M3: Preproduction
- **M0:** repo, style guide, technical spike plan, risk register.
- **M1:** voxel carve/edit prototype (0.5 m, 25 m asteroid, 60 fps).
- **M2:** build/anchoring prototype; mass/inertia readout; first machine.
- **M3:** factory tick prototype (10 machines, belts, power); vertical slice definition; go/no-go.

**Exit criteria:** carve a room, place a machine, see mass change; 60 fps on min spec; no architectural blockers.

#### M3–M9: Vertical slice (single-player core complete — see `docs/vertical_slice.md`)
- **Completed & verified in Godot 4.7.2 + Rust (`gdext` 0.5.6):**
  - 18 m voxel asteroid (32 bricks, 61,013 t, ~10.3 ms Rust greedy mesh rebuild, live concave trimesh collision, exact DDA raycast).
  - Parallel-transported radial local-gravity controller (WASD tangent walk, Space/Ctrl radial jetpack, ≤2° pole traversal, zero underside clipping).
  - Sub-surface ore scanner (`Hold Q`, `asteroid.gdshader` 30 m emissive iron/ice glow + faint permanent vein tint + O(1) live HUD composition percentages).
  - Hardness-timed drilling (`Hold LMB`, progress bar, Mk I–III range 3.5–6.5 m & power 1.0–4.0 upgrades), placeable remote-detonated demolition charges (`G` plant, `H` detonate 4 m blast sphere), and magnetized physical 3D ore/rock pickups.
  - 7-material Suit Cargo Manifest (`I`) with dynamic capacity bar, live credit valuation, slot selection, and `Jettison 1` / `Jettison stack` / `Vent all rock` for basalt and regolith.
  - 6 buildable machines (`1` Furnace 40 cr · `2` Mining Rig 70 cr · `3` Belt 10 cr · `4` Storage 20 cr · `5` Generator 80 cr · `6` Fabricator 90 cr) with surface-normal orientation, automatic foundation plinth extrusion (168/168 flat, 444/444 uneven valid), three-state hologram (Green/Amber/Red), directional belt flow arrow, de-overlapped look-at diagnostic panel, and `X` dismantle (50% refund).
  - End-to-end automated production & win loop: `Mining Rig → Belt → Furnace (10 iron + 5 ice → 8 steel) → Belt → Fabricator (4 steel → 2 steel beams) → Assay Terminal (T)` with itemised SpinBox partial/full selling and the **6-Steel-Beam Charter Contract (`+400 cr`)**, plus 8-step state-driven onboarding and Save v2 (`F5`/`F9`).
#### M15–M16: Alpha hardening (completed)
- **Completed & verified:** host-authoritative crew buys/upgrades/charge placement/sells, range/rate validation for edits/builds/deposits/collects/pickups/charges/contracts, atomic save + backup fallback, and `--host`/`--join` headless CLI. See `docs/alpha_hardening.md`.
- **Remaining before Alpha gate:** full server-side cargo/movement verification, interest management at sector scale, save transfer to migrated host, and the content sweep (currently 5 claims / 13 machines / 22 recipes toward 3 sectors / 50 machines / 120 recipes).

#### M14–M15: Alpha Phase 5 — Electronics content scale (completed)
- **Completed & verified:** copper/silicon ores and claim compositions, Rust v4 vertex colors, furnace copper/silicon recipes, Wire Mill/Circuit Assembler/Control Assembler, 7 data recipes, 13-machine Tab-paged build list, 17-slot manifest, 11-row terminal, and the Electronics contract (2 control units + 6 circuits → 1200 cr). See `docs/alpha_a5.md`.

#### M13–M14: Alpha Phase 3.3 — Co-op depth (completed)
- **Completed & verified:** shared host-owned crew bank and contract state, host-validated client build cost/range, dismantle range, capped/range-checked client voxel batches, and client-side rotor/glow/drill animation from synced state. Two-process tests confirmed wallet convergence, client contract delivery, shared build cost, and client visual animation. See `docs/alpha_a3.md`.

#### M12–M13: Alpha Phase 4 — Art/audio/onboarding pass (completed)
- **Completed & verified:** machine kit (bases, bolts, stripes, status lights, pipes/vents, hoppers/electrodes/arms/rams/fins/belt rails), 11-file procedural audio set + `AudioManager` machine loops/one-shots, blast/drill/scan VFX, deploy welcome overlay, and `STEP n/9` tutorial progress. See `docs/alpha_a4.md`.

#### M11–M12: Alpha Phase 3 — Co-op foundation (completed)
- **Completed & verified:** ENet host/join panel (`C`), remote player proxies at 20 Hz, host-authoritative voxel edit batches, machine placement/removal requests, 4 Hz machine-state snapshots, client deposit/collect requests, join claim snapshot, and single-player regression. Two-process loopback verification covered edits both directions, machine spawn/state, deposit/collect, and disconnect. See `docs/alpha_a3.md`.
- **A3.2 completed:** shared host-authoritative pickups and charge beacons; host detonation; 4 Hz belt item-position replication for client visuals.
- **Remaining for a full co-op launch:** client machine animation, shared crew economy/contracts, stronger server validation/anti-cheat, dedicated server, interest management, host migration.

#### M10–M11: Alpha Phase 2 — Persistent claims (completed)
- **Completed & verified:** `ClaimManager` live-claim swapping; 3 persistent claim profiles (18 m balanced, 22 m iron-rich, 20 m ice-rich); Claim Board (`M`) with unlock/travel; per-claim voxel edit log (carved holes persist), machines/belts, terminal, and player return point; save v3 with v2 migration; first-visit landing beacon (furnace + generator + terminal). See `docs/alpha_a2.md`.

#### M9–M10: Alpha Phase 1 — Cold Forge (completed)
- **Completed & verified:** data-driven recipe pipeline (`ContentDB` + `recipes.json` + `content_check.py`), 4 shared-runtime processors (Crusher, Arc Furnace, Assembler, Sinter Press), 3 new materials (concentrate, frame, brick), furnace concentrate recipes, 10-machine build list (`1–9/0`), 10-slot Suit Cargo Manifest, 6-row itemised Assay Terminal, and the follow-up **Cold Forge contract** (4 frames + 6 beams → `900 cr`). See `docs/alpha.md`.
- **Remaining before Alpha gate:** 2-player co-op sync spike, external 5–10 player onboarding playtest, and first Blender/ComfyUI art/audio pass.

**Exit criteria:** H1 (carve/build satisfying), H2 (mass legible), H4 (20-machine build <5 min) pass; 60 fps; 2-player co-op stable; "I want to keep playing" ≥70%.

#### M9–M15: Alpha
- 3 sectors, 50 machines, 120 recipes, 50 techs, 15 contracts, 6 vugs.
- 4-player co-op; dedicated server prototype; mod API v1; localization pipeline.
- Performance passes; content pipeline at speed.
- **M12:** alpha content lock for systems; **M15:** alpha gate.

**Exit criteria:** 8–12 h of content; 4-player stable; no blocker bugs; perf 60 fps; data-driven content validated.

#### M15–M21: Beta
- 6 sectors, 75 machines, 245 recipes, 110 techs, 40 contracts, 12 vugs.
- 3 endings; 9 languages; achievements; photo mode; Workshop.
- Balance, onboarding, accessibility, polish.
- **M18:** content complete; **M21:** beta gate/cert candidate.

**Exit criteria:** feature complete; content complete; perf targets; localization; cert checklist; crash-free >99%.

#### M21–M24: Launch
- Bugfix, balance, marketing, demo/Next Fest, cert, launch.
- **M22:** release candidate; **M23:** cert submission; **M24:** launch.

**Exit criteria:** 85%+ positive reviews in first month; no P0 bugs; server stability; refund rate <8%.

### 3.3 Post-launch
- 1.1 Deep Belt (+3 months), 1.2 Orbital (+6), 1.3 Workshop (+9), expansion (+12–18).
- Live ops: bugfix, balance, community, mod curation.

---

## 4. Budget

### 4.1 Assumptions
- 10–12 FTE for 24 months; average fully loaded cost $90k–$130k/year depending region.
- Contractors: audio $40k–$80k; writing $30k–$60k; VO $20k–$50k; localization $20k–$40k.
- Marketing: $300k–$600k (Steam page, demo, Next Fest, streamers, events).
- Tools/legal/QA: $100k–$200k.
- Contingency: 15%.

### 4.2 Estimate
| Item | Low | High |
|---|---:|---:|
| Core team (24 months) | $1.8M | $3.0M |
| Contractors | $110k | $230k |
| Marketing | $300k | $600k |
| Tools/legal/QA | $100k | $200k |
| Contingency (15%) | $350k | $600k |
| **Total** | **$2.7M** | **$4.6M** |

A lean 8-person, 30-month version can land at **$2.0M–$2.8M** with slower content. The plan is scalable; the vertical slice is the decision point.

### 4.3 Break-even
At $29.99, ~60% net after platform/taxes/refunds → ~$18/unit. Break-even:
- $2.7M → ~150k units.
- $4.6M → ~256k units.
A 250k–1.5M launch is plausible given comparables (Satisfactory 10–20M, DSP 2–5M, Astro Colony 50–100k). The vertical slice and demo are the main levers.

---

## 5. Blender pipeline

### 5.1 Standards
- **Scale:** 1 Blender unit = 1 m. Godot +Y up; Blender +Z up; glTF handles conversion.
- **Origin:** base center for machines/modules; pivot at attachment point for props.
- **Orientation:** -Z forward in Godot; document per asset.
- **Naming:** `SM_<family>_<tier>_<variant>`, `SK_` skeletal, `T_` texture, `M_` material, `UCX_` collision, `SOCK_` socket.
- **Collections:** `EXPORT_` prefix; one collection per asset; no stray objects.
- **Modifiers:** applied before export; triangulated; no n-gons.

### 5.2 Modular kits
- **Grid:** 1 m, 2 m, 4 m; 0.5 m for small props.
- **Kits:** industrial machine frame, hab module, orbital module, cave/vug, derelict, ship, decor.
- **Trim sheets:** 4K shared metal/paint/hazard; 2K props; 1K small.
- **Sockets:** item ports, power, heat, fluid, anchors, lights, VFX, camera.
- **LODs:** LOD0 full, LOD1 50%, LOD2 20%, billboard if needed.
- **Collision:** simple convex hulls; `UCX_` naming; no per-triangle for props; asteroid uses generated collision.

### 5.3 Materials
- PBR metallic/roughness; channel-packed masks; no unique 4K per prop.
- Triplanar rock shader in Godot; Blender preview approximates.
- Decals as separate meshes/planes; atlas.
- Emissive masks for lights/screens.
- Vertex color for AO/variation.

### 5.4 Export
- glTF 2.0 binary (`.glb`); apply transforms; +Y up; export custom properties (sockets, ports, mass).
- Godot import presets: mesh compression, LOD, collision, materials.
- Validation script checks:
  - Scale/bounds.
  - Triangle count vs. budget.
  - Material count ≤3 per asset.
  - UVs present; no overlapping for unique textures.
  - LODs and collision present.
  - Naming/sockets.
  - Textures ≤ budget; power-of-two.
- Asset browser/catalog in Godot; thumbnails; tags.

### 5.5 Animation
- Machine loops (idle, work, blocked), doors, lifts, drones, ships.
- Player first-person arms/tools; third-person for co-op/photo.
- Crew idles/walks; no complex cinematics.
- Animation budget: ≤20 bones per prop; ≤60 per character; blend trees for player.

---

## 6. ComfyUI pipeline

### 6.1 Purpose
ComfyUI is an **acceleration tool for concept, texture seeding, and marketing**, not a replacement for art direction or a source of shipping assets. Every generated image is a reference or a seed that a human artist refines.

### 6.2 Use cases
| Use | Output | Human pass |
|---|---|---|
| **Concept art** | Moodboards, machine silhouettes, vug/biome concepts, faction designs | Art director selects; artist paints/blocks |
| **Texture seeds** | Rock, metal, decals, wear patterns | Tileable fix, PBR derivation, cleanup |
| **UI icons** | Item/machine icon variants | Redraw/vectorize; consistent stroke/lighting |
| **Marketing** | Key art/capsule variants, social images | Artist composite; no fake gameplay |
| **Narrative** | Character/portrait moodboards | Artist final; actor/3D |

### 6.3 Workflow
1. **Brief:** art director writes a prompt brief with style keywords, references, constraints.
2. **Prompt library:** versioned prompts for each family; negative prompts; seed log.
3. **Model/LoRA:** licensed base model; train a LoRA on the project's own concept art/style guide; no artist-name prompts.
4. **Generate:** batches with fixed seeds; contact sheet.
5. **Curate:** art director selects; rejects are archived.
6. **Refine:** artist paints/blocks in Blender/2D; texture cleanup; icon redraw.
7. **Integrate:** export to Blender/Godot; validate; document provenance.
8. **Review:** legal/license check; style consistency; performance.

### 6.4 Guardrails
- No copyrighted characters, logos, or living-artist names in prompts.
- Use models with commercial licenses; keep license records.
- No raw AI output shipped as a final asset; human pass required.
- Disclose AI assistance where required (store page, credits).
- Keep a provenance log (prompt, model, seed, artist, date) for every derived asset.
- Do not generate fake gameplay screenshots or misleading marketing.

### 6.5 Texture generation
- Generate albedo/height/mask seeds; make tileable; derive roughness/metallic/AO in Blender/material editor.
- Artist paints over seams and adds project-specific details.
- Use trim sheets and shared materials to avoid a "generated" look.
- No AI-generated normal maps without cleanup; validate at engine scale.

---

## 7. Python and internal tools

| Tool | Purpose |
|---|---|
| `tools/wiki/*` | Wiki data extraction/benchmarks (already built) |
| `tools/market/steam_snapshot.py` | Market comparables (already built) |
| `tools/asset_validator.py` | Blender/glTF checks: scale, tris, LODs, collision, sockets, textures |
| `tools/data_validator.py` | Recipe/item/tech/contract references, cycles, localization keys |
| `tools/balance.py` | Simulate production chains, costs, progression; export CSV/markdown |
| `tools/localization.py` | Missing keys, pseudo-localization, text expansion |
| `tools/content_check.py` | Recipe JSON schema/reference validation (Alpha processors) |
| `tools/build.py` | Export presets, package, CI artifact, changelog |
| `tools/seed_fuzzer.py` | Generate/validate 100 asteroid seeds; hash golden seeds |

All tools are dependency-light, documented, and run in CI.

---

## 8. Production process

### 8.1 Cadence
- **Daily:** stand-up, shared build, blocker triage.
- **Weekly:** playtest, metrics review, scope check.
- **Bi-weekly:** milestone demo, risk review.
- **Monthly:** retrospective, budget burn, roadmap update.

### 8.2 Gates
- **Preproduction gate:** core prototype + perf path.
- **Vertical slice gate:** H1/H2/H4 + 60 fps + co-op + fun.
- **Alpha gate:** content pipeline + 4-player + no blockers.
- **Beta gate:** feature/content complete + perf + localization.
- **Launch gate:** cert + crash-free + reviews.

### 8.3 Scope control
- The cut list (`08-content-plan.md` §15) is the contract.
- Any addition requires removing something of equal cost or a schedule extension.
- "Would this survive the vertical slice?" is the first question.
- No feature without an owner, acceptance criteria, and a test.

### 8.4 QA
- In-house QA + external testers.
- Automated tests in CI; manual test plans per milestone.
- Bug severity: P0 crash/progression blocker; P1 major feature broken; P2 minor; P3 polish.
- No launch with open P0/P1.

---

## 9. Marketing and community

### 9.1 Positioning
- **Hook:** "The rock is the factory. The factory has mass."
- **Audience:** Satisfactory/Factorio/DSP/DRG/space-sim players.
- **Visual proof:** carve a room, build a machine, see the asteroid spin change.

### 9.2 Timeline
| When | Activity |
|---|---|
| Vertical slice | Steam page live; wishlist; first devlog |
| M12 | Demo; Next Fest; streamer previews |
| M15–M18 | Monthly devlogs; co-op showcases; modding teaser |
| M18–M21 | Beta; press/creator access; trailer |
| M21–M24 | Launch trailer; reviews; launch stream |
| Post-launch | Updates, modding showcase, community challenges |

### 9.3 Trailer beats
1. Silence; a drill bites rock; dust.
2. A room forms; lights snap on; a machine anchors.
3. Belt runs; factory hums; player walks through.
4. Asteroid spins; mass readout; route lines shift.
5. Ship docks; mass driver launches; ring segment.
6. Title: **INDSTEROIDS** — *A rock. A rig. A reason.*
7. Co-op shot; "1–4 players"; wishlist.

### 9.4 Community
- Discord; devlog; modding docs; blueprint sharing.
- No crypto, no NFTs, no review manipulation.
- Transparent roadmap; no dates without milestones.

---

## 10. Risk register

| Risk | P | I | Mitigation | Trigger |
|---|---|---|---|---|
| Voxel performance | High | High | Brick LOD, jobs, budgets, early prototype | <60 fps after 2 passes → reduce detail |
| Co-op sync | High | High | Server authority, interest mgmt, early prototype | >1% desync/4h → simplify |
| Scope creep | High | High | Cut list, gates, decision log | Schedule slip >6 weeks → cut P1/P2 |
| Content volume | High | Medium | Modular kits, data, reuse, contractor art | Alpha content <70% → cut sector/vugs |
| Onboarding | High | High | Tutorial claim, playtests, contextual UI | <60% build in 30 min → simplify |
| Mass/structure opaque | Medium | High | Telegraphing, UI, difficulty toggle | Players ignore/resent → reduce sim |
| Art production | Medium | High | Kitbash, trim sheets, ComfyUI assist, contractors | Asset backlog >8 weeks → cut variants |
| Funding | Medium | High | Vertical slice, publisher, wishlist | Runway <6 months → delay/cut |
| Engine limitation | Medium | Medium | GDExtension, floating origin, spikes | Blocker >4 weeks → evaluate |
| Legal (AI/IP) | Medium | Medium | License records, no artist names, human pass | Claim/dispute → remove asset |
| Burnout | Medium | High | Sustainable schedule, no crunch, rotation | Overtime >2 weeks → stop |
| Marketplace | Low | Medium | Wishlist, demo, streamers, co-op | Wishlist <30k at M18 → marketing push |

**Kill/pivot criteria:** if the vertical slice fails H1/H2/H4 after two iterations, pivot the core (e.g., smaller asteroids, simpler structure, more manual). If min-spec 60 fps is impossible after two optimization passes, reduce asteroid detail/count and scope the fantasy to smaller rocks. If co-op cannot be made stable by alpha, ship solo-first and add co-op post-launch (last resort; changes positioning).

---

## 11. Post-launch and live operations

- 1.1 Deep Belt (free): new sector, 2 vugs, 8 machines, 20 recipes, co-op QoL.
- 1.2 Orbital (free): station building, 2 ships, mass driver II, orbital contracts.
- 1.3 Workshop (free): mod API 2.0, challenge contracts, creative tools.
- Expansion: The Choir (paid): new act, precursor tech, 2 sectors, 15 machines, 30 recipes.
- Cosmetic packs (paid, optional): suits, paint, decor.
- No season pass, no loot boxes, no pay-to-win, no always-online.
- Live ops: monthly bugfix, quarterly content, community mod showcase.

---

## 12. Acceptance criteria

- [ ] Vertical slice meets H1/H2/H4 and 60 fps on min spec.
- [ ] Alpha has 3 sectors/50 machines/120 recipes and stable 4-player co-op.
- [ ] Beta is feature/content complete with localization, achievements, Workshop.
- [ ] Launch has no P0/P1 bugs, cert passed, crash-free >99%.
- [ ] Blender pipeline validates scale, LODs, collision, sockets, and textures.
- [ ] ComfyUI outputs are curated, human-refined, licensed, and disclosed.
- [ ] Python tools validate data/assets and run in CI.
- [ ] Budget and schedule have ≥15% contingency.
- [ ] Team works sustainable hours; no planned crunch.
- [ ] Marketing hits ≥50k wishlists before launch (target; adjust).
- [ ] Post-launch roadmap is resourced and transparent.

*Next: `99-references.md`.*
