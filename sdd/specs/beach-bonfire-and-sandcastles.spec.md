# Feature Specification: Evening beach bonfire with marshmallow roasting and buildable shoreline sandcastles

**Feature ID**: FEAT-038
**Date**: 2026-12-17
**Author**: Emmanuel Arroyo
**Status**: approved
**GitHub**: Milestone #38 — *Beach Bonfire, Marshmallows & Sandcastles*
**Verified against**: commit 769dadb

---

## 1. Player experience

### Goals

- **Crackling Beach Bonfire & Marshmallow Roasting (`E` / `X`).** On Golden Sand Beach (`(13.5, BEACH_Y, 45.5)`), a circle of coastal stones, 3 sit-on driftwood log benches, and a leaning acoustic beach guitar surround a warm bonfire with flickering flames, rising golden embers (`CPUParticles3D`), and warm firelight. Players can sit on the driftwood logs or press `E` / `X` by the fire to hold out a wooden skewer and **roast a golden marshmallow** (`+2 Sea Shells` + `"Bonfire night"` Summer Memory)!
- **Three Multi-Stage Buildable Sandcastles (`E` / `X`).** Three colorful beach pail-and-spade spots along the shoreline (`(-6.5, 47.2)`, `(5.8, 46.8)`, `(19.0, 47.5)`) let players sculpt sandcastles through **3 visual stages** (*Sandy Mound* → *Four-Tower Castle* → *Grand Royal Coral Castle* with shell battlements & pennant flag!), persisted in `SaveGame` (`[sandcastles]`) and unlocking `"Sandcastle architect"`.

---

## 2. Design & Codebase Contract

| File | Action | Verified Contract |
| --- | --- | --- |
| `scripts/beach_bonfire.gd` | NEW | Stone fire ring, driftwood logs (registered as sit-on benches), leaning acoustic guitar prop, animated flame meshes + ember particles + warm `OmniLight3D`, and marshmallow roasting trigger. |
| `scripts/sandcastle_spot.gd` | NEW | Beach bucket & spade marker + 3 progressive 3D sandcastle stages (`advance_stage()`, `set_stage(stage)`). |
| `scripts/swimmer.gd` & `scripts/save_game.gd` | MODIFY | Add held marshmallow skewer prop on `$Model/RightShoulder` (`set_holding_marshmallow`) and persist sandcastle stages (`get_sandcastle_stage`, `set_sandcastle_stage`) in `SaveGame`. |
| `scripts/resort_world.gd`, `scripts/main.gd`, `scripts/locale.gd`, `tools/autotest.gd` | MODIFY | Spawn `BeachBonfire` and 3 `SandcastleSpot`s, wire EN/ES HUD prompts & toasts, add `bonfire_night` and `sandcastle_architect` memories (bringing total Summer Memories to 21!), and verify in `--autotest`. |
