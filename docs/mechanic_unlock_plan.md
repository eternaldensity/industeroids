# Mechanic-Unlock Tech Plan

**Status:** Plan (not yet implemented)
**Goal:** Add 10 mechanic-unlock technologies that gate genuinely new systems, addressing the "wide but shallow" tech tree pain point. Each tech unlocks a new verb, not just a machine or a number.

---

## 1. Design principles

1. **Every tech must unlock a new verb.** If the tech only adds machines or improves numbers, it belongs in the existing bonus/unlock tiers.
2. **Each mechanic must be independently useful.** A player who skips a mechanic tech should still be able to progress; the tech makes the game *better*, not *possible*.
3. **Mechanic techs are late-game.** They require science packs and mid-to-late tier prerequisites. They should feel like rewards, not gates.
4. **Each mechanic must be testable.** Every unlock must have a smoke-test path.

---

## 2. The 10 mechanic techs

### T1: Mass Driver (after Cold Forge, ~stage 4)
- **Tech ID:** `mech_mass_driver`
- **Cost:** 4 science packs
- **Prereqs:** `alloys`
- **Unlocks:** Mass Driver machine (new)
- **Verb:** Launch materials between claims without traveling
- **System:** Projectile physics, claim-to-claim transfer, landing prediction
- **Effort:** Medium (new machine + physics + UI)
- **Verification:** Launch 5 ingots from claim A, catch on claim B

### T2: Claim Beacon (after Electronics, ~stage 6)
- **Tech ID:** `mech_claim_beacon`
- **Cost:** 4 science packs
- **Prereqs:** `nav`
- **Unlocks:** Claim Beacon machine (new)
- **Verb:** Fast travel to any claimed asteroid
- **System:** Beacon placement, teleport, cooldown
- **Effort:** Small (new machine + teleport)
- **Verification:** Place beacon, travel to another claim, return via beacon

### T3: Blueprint Saver (after Alloy, ~stage 8)
- **Tech ID:** `mech_blueprint`
- **Cost:** 4 science packs
- **Prereqs:** `computers`
- **Unlocks:** Blueprint Saver machine + blueprint items
- **Verb:** Save and redeploy machine layouts
- **System:** Layout serialization, blueprint items, placement from blueprint
- **Effort:** Medium (serialization + UI + items)
- **Verification:** Save a 5-machine layout, travel, redeploy from blueprint

### T4: Automated Claiming (after Systems, ~stage 10)
- **Tech ID:** `mech_auto_claim`
- **Cost:** 6 science packs
- **Prereqs:** `research`
- **Unlocks:** Auto-claim system (no new machine)
- **Verb:** Automatically claim nearby asteroids when you have credits
- **System:** Claim discovery, auto-unlock with credits, claim board update
- **Effort:** Small (logic only, no new machine)
- **Verification:** Approach an unclaimed asteroid with enough credits, auto-claim triggers

### T5: Drone Survey (after Research, ~stage 12)
- **Tech ID:** `mech_drone_survey`
- **Cost:** 6 science packs
- **Prereqs:** `nav`, `research`
- **Unlocks:** Drone Survey machine (new)
- **Verb:** Reveal claim composition from orbit without landing
- **System:** Claim data API, UI overlay, drone flight
- **Effort:** Medium (new machine + UI + data)
- **Verification:** Deploy drone, see composition of a claim without visiting

### T6: Automated Contract Delivery (after Energy, ~stage 14)
- **Tech ID:** `mech_auto_contract`
- **Cost:** 8 science packs
- **Prereqs:** `energy`, `research`
- **Unlocks:** Auto-deliver system (no new machine)
- **Verb:** Auto-deliver contract materials when thresholds are met
- **System:** Threshold monitoring, auto-consume, notification
- **Effort:** Small (logic only)
- **Verification:** Fill cargo with contract materials, auto-deliver triggers

### T7: Automated Sorting (after Cold Forge, ~stage 4)
- **Tech ID:** `mech_auto_sort`
- **Cost:** 4 science packs
- **Prereqs:** `automation`
- **Unlocks:** Sorter upgrade (multi-output)
- **Verb:** Machines auto-route output to nearest belt/storage
- **System:** Belt network intelligence, auto-deposit
- **Effort:** Medium (belt routing logic)
- **Verification:** Place sorter, feed mixed ore, outputs route correctly

### T8: Drone Carrier (after Electronics, ~stage 6)
- **Tech ID:** `mech_drone_carrier`
- **Cost:** 4 science packs
- **Prereqs:** `drone`
- **Unlocks:** Drone Carrier machine (new)
- **Verb:** Autonomous pickup carrier that collects drops
- **System:** Drone AI, pathfinding, pickup collection
- **Effort:** Large (AI + pathfinding)
- **Verification:** Deploy drone, it collects drops within 20 m

### T9: Multi-Claim Co-op (after Systems, ~stage 10)
- **Tech ID:** `mech_multi_claim_coop`
- **Cost:** 8 science packs
- **Prereqs:** `systems`, `research`
- **Unlocks:** Multi-claim co-op system (no new machine)
- **Verb:** Co-op sessions span multiple claims simultaneously
- **System:** Per-claim state sync, claim switching in co-op, interest management across claims
- **Effort:** Large (networking + state)
- **Verification:** Two players on different claims, shared crew bank

### T10: Remote Mining (after Energy, ~stage 14)
- **Tech ID:** `mech_remote_mining`
- **Cost:** 8 science packs
- **Prereqs:** `energy`, `research`
- **Unlocks:** Remote Mining Rig (new)
- **Verb:** Deploy mining rigs to claims you're not physically on
- **System:** Remote placement, remote power, remote collection
- **Effort:** Large (remote simulation)
- **Verification:** Deploy rig on claim A from claim B, collect output remotely

---

## 3. New machines required

| Machine | Tech | Cost (cr) | Power (kW) | New verb |
|---|---|---:|---:|---|
| Mass Driver | mech_mass_driver | 350 | 80 | Launch materials between claims |
| Claim Beacon | mech_claim_beacon | 200 | 20 | Fast travel to claimed asteroids |
| Blueprint Saver | mech_blueprint | 250 | 40 | Save/redeploy machine layouts |
| Drone Survey | mech_drone_survey | 300 | 50 | Reveal claim composition remotely |
| Drone Carrier | mech_drone_carrier | 280 | 60 | Autonomous pickup collection |
| Remote Mining Rig | mech_remote_mining | 200 | 35 | Deploy rigs on distant claims |

6 new machines. Total machines: 75 → 81.

---

## 4. Implementation order

### Phase A: Small, high-value (1–2 days each)
1. **Claim Beacon** — teleport + cooldown. No new physics.
2. **Automated Claiming** — logic only, no new machine.
3. **Automated Contract Delivery** — logic only, no new machine.

### Phase B: Medium (3–5 days each)
4. **Mass Driver** — projectile physics + transfer.
5. **Blueprint Saver** — layout serialization + items.
6. **Drone Survey** — claim data API + UI overlay.
7. **Automated Sorting** — belt routing intelligence.

### Phase C: Large (1–2 weeks each)
8. **Drone Carrier** — AI + pathfinding.
9. **Multi-Claim Co-op** — networking + state.
10. **Remote Mining** — remote simulation.

---

## 5. Tech tree integration

Each mechanic tech is added to `data/content/techs.json` with:
- `category`: "mechanic"
- `bonus`: {} (no passive bonus; the unlock IS the reward)
- `unlocks`: [] (no machine; the system is the unlock)
- `auto`: false

The `TechTree` needs a new method: `is_mechanic_unlocked(mech_id: String) -> bool` that checks if the tech is in `unlocked`. Systems check this before enabling their feature.

Example:
```gdscript
func is_mechanic_unlocked(mech_id: String) -> bool:
    var tech_id := "mech_" + mech_id
    return is_unlocked(tech_id)
```

---

## 6. Save/load

Each mechanic's state (beacon positions, blueprints, drone states) must be serialized. Add to `ClaimManager` snapshots and `SaveManager` player data.

---

## 7. Verification

Each mechanic tech must have a smoke test:
- **Claim Beacon:** place, travel, return.
- **Automated Claiming:** approach unclaimed claim with credits, auto-claim.
- **Automated Contract Delivery:** fill cargo, auto-deliver.
- **Mass Driver:** launch + catch.
- **Blueprint Saver:** save + redeploy.
- **Drone Survey:** deploy + see composition.
- **Automated Sorting:** mixed ore → correct outputs.
- **Drone Carrier:** deploy + collect drops.
- **Multi-Claim Co-op:** two players, different claims, shared bank.
- **Remote Mining:** deploy rig remotely, collect output.

---

## 8. Pain points addressed

| Pain point | Mechanic tech |
|---|---|
| "Entirely linear without unlocking anything novel" | All 10 (each adds a new verb) |
| "Parallel chains are palette swaps" | Automated Sorting (logistics verb) |
| "No exploration verb" | Drone Survey, Claim Beacon |
| "No meta verb" | Blueprint Saver |
| "No automation beyond belts" | Automated Claiming, Auto-Contract, Remote Mining, Drone Carrier |
| "Co-op is single-claim only" | Multi-Claim Co-op |

---

## 9. What this does NOT address

- **Content volume:** Still need more recipes, materials, and sectors for the Beta/Launch targets.
- **Visual differentiation:** Machine silhouettes are still mostly box-based. The `.glb` toppers help but the base is identical.
- **Contract reward scaling:** Template rewards are now value-based (done in recommendation 3), but story contract rewards are still flat.
- **Tech tree depth:** The 72 bonus tiers are still incremental. Mechanic techs add novelty but don't replace the bonus tiers.

---

## 10. Implementation order (recommended)

1. Claim Beacon (small, high-value, new verb: fast travel)
2. Automated Claiming (small, logic only)
3. Automated Contract Delivery (small, logic only)
4. Automated Sorting (medium, belt routing)
5. Mass Driver (medium, physics)
6. Blueprint Saver (medium, serialization)
7. Drone Survey (medium, UI)
8. Drone Carrier (large, AI)
9. Multi-Claim Co-op (large, networking)
10. Remote Mining (large, remote simulation)

Each phase should be committed separately with smoke tests.
EOF
python3 tools/check_docs.py | tail -2