# Feature Specification: Open-world 3D land physics, jumping, and vault-out from any pool edge

**Feature ID**: FEAT-026
**Date**: 2026-12-14
**Author**: Emmanuel Arroyo
**Status**: approved
**GitHub**: Milestone #26 — *Open-World Locomotion & Vault-Out*
**Verified against**: commit a8d19b8

---

## 1. Player experience

### Goals

- **Vault out over any pool edge.** In addition to the two chrome pool ladders (`E` / `X`), swimming right up to any pool rim at the surface and pressing `Space` / `A` vaults smoothly up onto the deck into upright land exploration (with a brief localized prompt when at the rim).
- **True 3D land physics & free jumping.** On land, `Swimmer` switches to a grounded standing `CapsuleShape3D` collider using `move_and_slide()`, real `18.0 m/s²` gravity, snappy `Space` / `A` jumping (`6.6 m/s`), and solid collisions with the resort lawn, boardwalks, buildings, cabanas, and fences.
- **Seamless pool re-entry & open resort bounds.** Walking or jumping over any side of the pool basin smoothly transitions back into swimming with a water splash and expanding foam ring. Movement bounds open up across the resort perimeter (`x ∈ [-52, 52]`, `z ∈ [-34, 70]`).
- **Comfortable open-world camera.** `CameraRig` elevates the look pivot slightly while standing on land and pulls cleanly around solid layer-1 geometry.

---

## 2. Design

| File | Action | Notes |
| --- | --- | --- |
| `scenes/pool_environment.tscn` | MODIFY | Enable `use_collision = true` on `Lawn` (`CSGCombiner3D`) so the entire resort ground is solid on physics layer 1. |
| `scripts/swimmer.gd` | MODIFY | Switch collider between swimming `SphereShape3D` and standing `CapsuleShape3D`; drive `Locomotion.WALKING` with `move_and_slide()`, gravity, `Space`/`A` jumping, and `can_vault_pool_edge()` / `start_edge_vault()`; expand resort bounds; support `jump_on_land()`. |
| `scripts/camera_rig.gd` | MODIFY | Smoothly lift pivot slightly when standing on land and keep existing layer-1 raycast wall avoidance. |
| `scripts/main.gd` & `scripts/locale.gd` | MODIFY | Show localized rim vault prompt (`Press Space / A to climb out`) when at a pool edge with no higher-priority prompt. |
| `tools/autotest.gd` | MODIFY | Verify land jumping (`jump_on_land()` raises swimmer cleanly above deck and lands solidly on floor) and vaulting out over a non-ladder pool rim edge. |
