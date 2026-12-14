# Feature Specification: Poolside world and atmosphere

**Feature ID**: FEAT-008
**Date**: 2026-12-14
**Author**: Emmanuel Arroyo
**Status**: shipped (2026-12-14)
**GitHub**: Milestone #7 — *Poolside World*
**Verified against**: commit c9d696c

---

## 1. Player experience

### Problem

Outside the tiled pool deck, the current world is an empty flat green plane stretching to the horizon, and the deck itself has only the diving board and two swimmers. Adding warm, sunlit neighborhood poolside scenery makes the title screen and swim feel like a real summer afternoon without hurting the 60 FPS target on Intel Iris Graphics 540.

### Goals

- **A cozy, sunlit summer backyard pool.** Surround the pool deck (`x ∈ [-10, 10]`, `z ∈ [-16.5, 16.5]`) with a warm white slatted wooden fence, lush layered garden shrubs, and stylized summer trees casting gentle shadows.
- **Lived-in poolside deck props.** Add two stainless pool ladders on the basin edges (outside swim/encounter paths), wooden lounge chairs with colorful beach towels, and angled pastel/bright summer umbrellas around the west, south, and east deck without obstructing either swimmer (`BraceletOwner` at `(-2.4, 0.3, -12.7)`, `GogglesOwner` at `(6.35, 0.3, 3.2)`) or the future west-edge swimmer (`(-6.2, 0.3, -2.5)`).
- **A gentle floating ring on the water.** Add a sunny coral-and-white inflatable pool ring (`PoolFloat`) bobbing calmly on the water surface in the southwest corner (`(-4.2, 0.0, 8.8)`), well clear of swim lanes and lost treasures, with soft vertical bob and roll synced to time.
- **Zero performance regression.** Use lightweight primitive meshes and shared materials (`StandardMaterial3D`) inside a dedicated sub-scene `scenes/props/poolside_props.tscn` instanced under `PoolEnvironment`, maintaining ~60 FPS on Intel Iris 540.

### Out of scope

- Interactive climbing on ladders or sitting on lounge chairs.
- Physics-driven pushing of the pool float (it bobs visually in place as calm scenery).
- Third-party 3D models or external textures.

---

## 2. Design

### Spatial clearance map

- **Keep clear for swimmers & encounters:**
  - North deck around `BraceletOwner` `(-2.4, 0.3, -12.7)` and `DivingBoard` `(0, 1.04, -11.6)`
  - East deck around `GogglesOwner` `(6.35, 0.3, 3.2)` (`z ∈ [0.5, 5.5]`)
  - West deck around future `KeyOwner` `(-6.2, 0.3, -2.5)` (`z ∈ [-5.0, 0.0]`)
  - Pool basin interior (`x ∈ [-6, 6]`, `z ∈ [-12.5, 12.5]`) except the decorative corner `PoolFloat` at `(-4.2, 0.0, 8.8)` and slim wall-hugging ladder rails at `(-5.95, 0, 5.8)` and `(5.95, 0, -6.5)` (no collision on ladders/float so the swimmer can never snag!).
- **Props placement (`scenes/props/poolside_props.tscn`, origin `(0, 0, 0)`):**
  - **Pool ladders (2):** Southwest wall `(-5.92, 0.3, 5.8)` facing `+X` and northeast wall `(5.92, 0.3, -6.5)` facing `-X` (twin chrome vertical rails curving onto deck + 4 submerged rungs).
  - **Lounge chairs + towels (4):**
    - West deck north: `(-8.1, 0.3, -8.5)` (coral towel) & `(-8.1, 0.3, -5.8)` (turquoise towel) with a sunny yellow umbrella at `(-8.3, 0.3, -7.1)`.
    - East deck south: `(8.1, 0.3, 8.6)` (mint towel) & `(8.1, 0.3, 11.2)` (lavender towel) with a sky-blue umbrella at `(8.3, 0.3, 9.9)`.
    - East deck north: `(8.1, 0.3, -9.5)` (coral-striped umbrella at `(8.3, 0.3, -8.2)`).
  - **Bobbing pool float (`PoolFloat`):** `(-4.2, 0.0, 8.8)` — bright coral-orange torus with white decorative stripes gently bobbing and tilting via `scripts/pool_float.gd`.
  - **Courtyard perimeter fence (`x = ±15.5`, `z = ±21.5`):** warm white posts + horizontal rails framing the lawn.
  - **Stylized summer trees & hedges:** 10 trees + 12 layered bush clusters distributed organically around the lawn outside the fence (`x ∈ [-24, 24]`, `z ∈ [-28, 28]`), giving rich depth on both `TitleCamera` and `Main` views without blocking sunlight onto the pool floor.

### Integration points

| File | Action | Notes |
| --- | --- | --- |
| `scripts/pool_float.gd` | CREATE | Gentle bobbing/rocking animation at `Water.LEVEL`. |
| `scenes/props/poolside_props.tscn` | CREATE | Self-contained poolside scenery scene (ladders, loungers, umbrellas, pool float, courtyard fence, hedges, and stylized trees). |
| `scenes/pool_environment.tscn` | MODIFY | Instance `PoolsideProps` as a child of `PoolEnvironment` so both `TitleScreen` and `Main` share the living backyard pool. |

---

## 3. Modules

### Module 1: Poolside scenery props, bobbing float, and courtyard perimeter (`TASK-022`)

- **Files**: `scripts/pool_float.gd`, `scenes/props/poolside_props.tscn`, `scenes/pool_environment.tscn`
- **Responsibility**: Author the lightweight poolside props and courtyard perimeter, instance them in `PoolEnvironment`, verify unobstructed sightlines/encounters/shadows and ~60 FPS on Intel Iris 540 across title and 2-encounter `--autotest`.

---

## 4. Acceptance criteria

- [x] `PoolEnvironment` includes ladders, lounge chairs with towels, umbrellas, a bobbing `PoolFloat`, a courtyard perimeter fence, shrubs, and stylized summer trees visible on both `TitleScreen` and `Main`.
- [x] No prop obstructs `BraceletOwner`, `GogglesOwner`, the diving board, the future west-edge swimmer zone, or any swim/autotest path.
- [x] `godot --headless --path . --import` and full 2-encounter `--autotest` pass at ~60 FPS on Intel Iris 540 with zero errors or exit warnings; screenshots inspected.

---

## 5. Revision history

| Version | Date | Author | Change |
| --- | --- | --- | --- |
| 1.0 | 2026-12-14 | Emmanuel Arroyo | Approved spec under autonomous session authorization (Milestone #7). |
