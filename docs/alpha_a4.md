# Alpha Phase 4 — Art, Audio & Onboarding Pass

**Status:** Implemented and verified
**Goal:** Replace silent grey-box machines with readable industrial silhouettes, add a procedural soundscape and tactile feedback, and give the first launch a deliberate onboarding moment.
**Build:** Godot 4.7.2 + Rust GDExtension

---

## 1. Machine art kit

A reusable `MachineKit` (`game/factory/machine_kit.gd`) adds low-poly industrial detail without bespoke models:

- Dark skid/base plates and corner bolts.
- Yellow/black warning-stripe panels (`warning_stripe.gdshader`).
- Emissive status lights (orange furnace, teal fabricator, cyan generator, etc.).
- Side pipes, front vents, cooling fins.
- Machine-specific silhouettes:
  - **Crusher:** top hopper and output pipe.
  - **Arc Furnace:** twin top electrodes and side exhaust.
  - **Assembler:** side joint arms.
  - **Sinter Press:** top hydraulic ram and press plate.
  - **Mining Rig:** paired hydraulic pistons and warning band.
  - **Belt:** side rails and support legs.
- Applied to furnace, fabricator, crusher/arc/assembler/sinter, mining rig, generator, storage, belt, and terminal.

## 2. Procedural audio

`tools/gen_audio.py` deterministically synthesizes 11 mono 22,050 Hz WAVs (no external samples):

| File | Use |
|---|---|
| `ambience.wav` | Low orbital/industrial drone loop |
| `drill_loop.wav` | Contact-conduction drill motor + grind |
| `furnace_loop.wav` | Roaring furnace bed + crackle |
| `belt_loop.wav` | Conveyor motor hum + rhythmic clicks |
| `scan.wav` | Sonar scanner ping |
| `charge_arm.wav` | Charge arming beeps |
| `explosion.wav` | Blast/rumble |
| `pickup.wav` | Magnetic ore chime |
| `success.wav` | Charter/forge confirmation chord |
| `ui_click.wav` | UI click |
| `break.wav` | Rock fracture crack |

`AudioManager` autoload:
- Loads/loops the ambience and drill streams.
- Auto-attaches 3D loops to machines and belts; volume/pitch follow powered/processing/item state.
- Plays positional explosion/break/charge/pickup one-shots and UI scanner/success/click sounds.
- Drill pitch and volume respond to material hardness and active drilling.
- Pickup chimes rise in pitch across quick consecutive collections.

## 3. VFX

`game/world/vfx.gd`:
- **Blast:** expanding emissive sphere, orange flash light, and fast fade.
- **Drill chips:** small emissive mineral chips with random outward arcs.
- **Scan pulse:** expanding emissive ring when the scanner activates.

All VFX are lightweight primitive meshes/tweens, not heavy particle systems, and are reused for both single-player and co-op clients.

## 4. Onboarding polish

- **Deploy overlay:** launches with the INDSTEROIDS title, tagline, control summary, and `CLICK OR PRESS ANY KEY TO DEPLOY`. The world is paused and the mouse is visible until dismissed.
- **Tutorial progress:** the objective banner now reads `STEP 3/9 · …`, making the state-driven chain legible.
- The welcome panel closes cleanly into the first scan objective.

## 5. Verification

- AudioManager reported **11 streams**, **2 starter machine loops**, ambience playing, and successful drill/scan/pickup/success/click one-shot calls in headless mode.
- VFX smoke test exercised blast, drill chips, scan pulse, and a real charge detonation with no runtime errors.
- Rendered screenshots verified the welcome overlay, tutorial step counter, and a 10-machine art lineup with distinct silhouettes, status lights, bases, stripes, hopper, electrodes, arms, hopper ram, and belt rails.
- Existing docs/content/balance/tests checks remain green.

---

## 6. Remaining art/audio work

- Hand-authored machine kits/textures and LODs (current machines are primitive-kit art).
- Recorded VO, radio conversations, and original music score.
- Full dynamic mix, separate audio buses, and accessibility captions.
- Client machine visual animation (state syncs, rotors/glow remain static on clients).
- Photo mode and final UI art pass.

**Next:** A5 — content scale (copper/silicon/electronics chain, more contracts, blueprints) or A3.3 co-op depth.
