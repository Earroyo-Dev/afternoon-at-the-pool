# Task: Add golden-hour progression, underwater caustics, and interactive pool float

**Task ID**: TASK-026
**Feature**: FEAT-012 ([`sdd/specs/living-afternoon.spec.md`](../../specs/living-afternoon.spec.md))
**Issue**: #52
**Status**: completed (2026-12-14)
**Assigned-to**: Antigravity
**Depends-on**: none

---

## Goal

Bring the afternoon pool to life with animated underwater caustics in `shaders/tiles.gdshader`, smooth mid-afternoon-to-golden-hour lighting progression in `scripts/pool_atmosphere.gd`, swimmer-interactive drifting on `scripts/pool_float.gd`, and gentle surface foot ripples on `scripts/key_owner.gd`.

## Acceptance criteria

- [x] `shaders/tiles.gdshader` renders smooth procedural caustic shimmer below `Water.LEVEL` with `caustic_color` and `caustic_strength` uniforms.
- [x] `PoolAtmosphere` warms sun angle, sun color/energy, `ProceduralSkyMaterial` colors, and caustic tint smoothly as encounters are returned, and snaps cleanly on `Continue`.
- [x] `PoolFloat` responds smoothly to swimmer nudges near the surface while staying inside pool basin bounds.
- [x] `KeyOwner` displays gentle animated water-surface ripple rings beneath its kicking feet.
- [x] `tools/autotest.gd` verifies `PoolAtmosphere.get_progress()` reaches `1.0` after all returns and `PoolFloat` responds cleanly, running at ~60 FPS on Intel Iris 540.

## Completion note

Implemented procedural underwater caustics in `shaders/tiles.gdshader` (verified zero FPS delta vs caustics off on Intel Iris 540), progressive golden-hour afternoon lighting in `scripts/pool_atmosphere.gd` using `Sky.PROCESS_MODE_INCREMENTAL`, interactive swimmer-nudged drifting on `scripts/pool_float.gd`, and animated surface foot ripples under `KeyOwner`. Verified visually via screenshots and full `--autotest`.
