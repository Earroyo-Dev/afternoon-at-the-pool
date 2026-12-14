# Feature Specification: Evening magic, living swimmers, and acrobatic dive

**Feature ID**: FEAT-020
**Date**: 2026-12-14
**Author**: Emmanuel Arroyo
**Status**: approved
**GitHub**: Milestone #20 — *Evening Magic & Acrobatic Dive*
**Verified against**: commit 399bfa2

---

## 1. Player experience

### Goals

- **Living swimmer head look-at.** When the player swims up to or walks near any of the 5 poolside swimmers (within `6.0 m`), that swimmer gently turns their head to look toward the player (clamped to `±48°` yaw), blending smoothly back to their natural waiting or celebration pose as the player moves away.
- **Warm sunset fairy lights.** Festoon string lights draped along the north, east, and west white courtyard fence stay unlit in bright mid-afternoon and warm smoothly into glowing golden lanterns (`progress > 0.55 → 1.0`) accompanied by two lightweight non-shadow warm corner `OmniLight3D` accents.
- **Drifting summer clouds.** Seven stylized low-poly puffy clouds drift gently across the sky overhead (`cast_shadow = OFF`) and shift from sunlit summer white to warm golden-hour peach-rose as the afternoon progresses.
- **Optional mid-air diving board flip.** While airborne after launching off the north diving board, pressing `Space` / `A` (`rise`) performs a crisp 360-degree tucked forward somersault before straightening into a splash entry.

---

## 2. Design

| File | Action | Notes |
| --- | --- | --- |
| `scripts/poolside_owner.gd` | MODIFY | Smoothly blend `$Model/Head` yaw/pitch toward `Swimmer` when within `6.0 m` and above deep water. |
| `scripts/fairy_lights.gd` | NEW | Procedural festoon cords, shared emissive warm amber lantern bulbs along north/east/west fence spans, and 2 non-shadow corner `OmniLight3D`s controlled by `set_evening_intensity(intensity)`. |
| `scripts/sky_clouds.gd` | NEW | Procedural drifting multi-sphere stylized summer clouds (`cast_shadow = OFF`) controlled by `set_golden_progress(t)`. |
| `scripts/poolside_props.gd` | MODIFY | Instantiate `FairyLights` and `SkyClouds` as children of `PoolsideProps`. |
| `scripts/pool_atmosphere.gd` | MODIFY | Drive `FairyLights.set_evening_intensity(...)` and `SkyClouds.set_golden_progress(...)` alongside sun/sky/caustic transitions. |
| `scripts/swimmer.gd` | MODIFY | Add `is_airborne_from_board()`, `has_board_flipped()`, and `trigger_board_flip()` with tucked 360° forward flip during `BoardPhase.AIRBORNE`. |
| `scripts/main.gd` | MODIFY | Display localized airborne flip prompt (`Press Space / A to flip!`) during `BoardPhase.AIRBORNE`. |
| `scripts/locale.gd` | MODIFY | Add Spanish translation for the airborne flip prompt. |
| `tools/autotest.gd` | MODIFY | Trigger and assert mid-air diving board flip and golden-hour fairy-light activation (`evening_intensity > 0.9`). |

---

## 3. Codebase Contract

### Exists (verified at commit 399bfa2)
- `scripts/poolside_owner.gd` → `PoolsideOwner._process(delta)` calls `_apply_waiting_pose()` / `_apply_returned_pose()` on all 5 swimmer scenes, each containing `$Model/Head`.
- `scripts/poolside_props.gd` → builds courtyard fence at `half_x = 15.5`, `half_z = 21.5`, `LAWN_Y = 0.28`.
- `scripts/pool_atmosphere.gd` → `_apply(t, update_sky)` updates sun, sky, and caustics from `0.0` to `1.0`.
- `scripts/swimmer.gd` → `BoardPhase.AIRBORNE` drives parabolic diving board flight.

### Does not exist (added by this feature)
- `scripts/fairy_lights.gd`
- `scripts/sky_clouds.gd`
