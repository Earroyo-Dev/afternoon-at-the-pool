# Feature Specification: Living afternoon atmosphere

**Feature ID**: FEAT-012
**Date**: 2026-12-14
**Author**: Emmanuel Arroyo
**Status**: shipped (2026-12-14)
**GitHub**: Milestone #11 — *Living Afternoon*
**Verified against**: commit 03f3fbc

---

## 1. Player experience

### Problem

The pool stays locked at one lighting angle from start to finish, submerged tiles have no animated sunlight caustics, the inflatable pool float ignores the swimmer, and the west swimmer's kicking feet produce no ripples on the water surface.

### Goals

- **Animated underwater caustics.** Add lightweight procedural dual-wave sunlight caustics to `shaders/tiles.gdshader` below `Water.LEVEL` so the pool floor and lower walls shimmer naturally without adding draw calls or textures.
- **Progressive golden-hour lighting.** Add `PoolAtmosphere` (`scripts/pool_atmosphere.gd`) under `PoolEnvironment` to smoothly warm the sun angle, light color/energy, `ProceduralSkyMaterial` horizon colors, and caustic tint as treasures are returned (`0.0` mid-afternoon → `1.0` golden hour), restoring immediately on `Continue`.
- **Interactive inflatable pool float.** Let `PoolFloat` (`scripts/pool_float.gd`) gently drift with water drag, playful tilt wobble, and cushioned basin-wall rebounds when the swimmer bumps into it near the surface.
- **West-swimmer foot ripples.** Add gentle expanding water-surface ripple rings beneath `KeyOwner`'s dangling kicking feet.

---

## 2. Design

| File | Action | Notes |
| --- | --- | --- |
| `shaders/tiles.gdshader` | MODIFY | Add procedural submerged caustic shimmer below `water_level` with `caustic_color` and `caustic_strength` uniforms. |
| `scripts/pool_atmosphere.gd` | CREATE | Interpolates `Sun`, `WorldEnvironment` sky, and tile caustic warmth based on returned-treasure progress (`0.0..1.0`). |
| `scenes/pool_environment.tscn` | MODIFY | Make `sky_material`, `sky`, and `tiles` `resource_local_to_scene = true`; add `PoolAtmosphere` child node. |
| `scripts/main.gd` | MODIFY | Drive `$PoolEnvironment/PoolAtmosphere.set_progress(...)` on `_ready()` (immediate) and after each `_return_item()` (smooth transition). |
| `scripts/pool_float.gd` | MODIFY | Gently respond to `Swimmer` surface nudges with water drag, wobble tilt, and cushioned pool-wall bounds. |
| `scripts/key_owner.gd` | MODIFY | Add lightweight procedural expanding surface ripple rings under the kicking feet. |

---

## 3. Acceptance criteria

- [x] Submerged pool tiles and walls display animated caustic shimmer below `Water.LEVEL` with zero artifacts above water.
- [x] `PoolAtmosphere` smoothly shifts sun angle, light warmth, sky horizon colors, and caustic warmth from mid-afternoon (`0.0`) to golden hour (`1.0`) as treasures are returned (and restores immediately on `Continue`).
- [x] Swimming into `PoolFloat` near the surface gently pushes it across the water with soft water drag and cushioned bounces inside the pool basin walls.
- [x] Gentle expanding water-surface ripples pulse beneath `KeyOwner`'s kicking feet.
- [x] `godot --headless --path . --import` and full `--autotest` pass at ~60 FPS on Intel Iris 540 with zero runtime or exit warnings.
