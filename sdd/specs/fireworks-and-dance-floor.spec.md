# Feature Specification: Beach Fireworks Show & Sunset Bar Dance Floor

**Feature ID**: FEAT-041
**Date**: 2026-12-21
**Author**: Emmanuel Arroyo
**Status**: approved
**GitHub**: Milestone #41 — *Beach Fireworks & Sunset Bar Dance Floor*
**Verified against**: commit 058bc66

---

## 1. Player experience

### Goals

- **Interactive Beach Fireworks Show (`E` / `X`).** A red-and-gold fireworks mortar crate beside the Sunset Pier entrance on Golden Beach (`(4.2, 0.295, 49.2)`) fires a staggered **5-rocket tropical fireworks display** soaring `20–26 m` over the Turquoise Ocean and exploding into vibrant multicolored radial star-shells (`CPUParticles3D` + brief colored sky flash lights), awarding `+2 shells` on first show and unlocking `"Fireworks finale"` (`fireworks_show`).
- **Illuminated Sunset Bar Dance Floor (`E` / `X`).** Beside the Sunset Terrace Bar (`(-19.2, 0.34, 2.8)`), a glowing 4×4 color-pulsing tile dance floor flanked by twin beach speaker towers lets the player press `E` / `X` to bust out an animated rhythmic tropical dance routine (`Locomotion.DANCING`), awarding `+2 shells` on first dance and unlocking `"Sunset dancer"` (`sunset_dancer`).

---

## 2. Design & Codebase Contract

| File | Action | Verified Contract |
| --- | --- | --- |
| `scripts/beach_fireworks.gd` | NEW | Fireworks mortar crate, 5-rocket staggered launch sequencer, ascending glowing comets, multicolored radial explosion bursts (`CPUParticles3D`), and sky-flash `OmniLight3D` (`trigger_show()`, `is_show_active()`). |
| `scripts/dance_floor.gd` | NEW | Glowing 4×4 color-cycling tile floor, twin speaker towers, overhead fairy/disco lights, and proximity check (`is_player_on_floor(swimmer)`). |
| `scripts/swimmer.gd` | MODIFY | Add `Locomotion.DANCING`, `start_dancing(center)`, `stop_dancing()`, `is_dancing()`, and rhythmic arms/hips/bounce dance animation (any movement or `Space` / `E` exits cleanly). |
| `scripts/resort_world.gd`, `scripts/main.gd`, `scripts/locale.gd`, `tools/autotest.gd` | MODIFY | Spawn `BeachFireworks` and `DanceFloor`, wire prompts/rewards, add `fireworks_show` & `sunset_dancer` memories (26 Summer Memories total!), localize EN/ES, and verify in `--autotest`. |
