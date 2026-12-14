# Feature Specification: Playable diving board, swim dash, and pool toys

**Feature ID**: FEAT-016
**Date**: 2026-12-14
**Author**: Emmanuel Arroyo
**Status**: shipped (2026-12-14)
**GitHub**: Milestone #15 — *Diving Board & Pool Toys*
**Verified against**: commit 6b26071

---

## 1. Player experience

### Problem

The north-end diving board is purely decorative, swimming across the 25-meter basin has only one steady pace, the inflatable ring is the only surface toy, and the surrounding garden hedges have no gentle wildlife motion.

### Goals

- **Playable diving board.** Add a `DivingBoardZone` (`Area3D`) at the north pool edge below the diving board `(0.0, -0.1, -11.5)`. Surfacing there displays `"Press E / X to climb the diving board"` (localized EN/ES); pressing interact triggers a smooth, joyful spring-and-dive arc off the board tip (`y` peak `2.55 m`) plunging into the pool at `(0.0, -1.8, -6.8)` with a big splash burst and audio cue.
- **Swim dash (`sprint` action).** Bind `Shift` / Gamepad `LT` (`JOY_AXIS_TRIGGER_LEFT`) to boost surface (`3.0 → 4.5 m/s`) and underwater (`2.6 → 3.8 m/s`) swimming speed with faster limb strokes and wakes.
- **Interactive beach ball.** Add a colorful 6-panel inflatable `BeachBall` (`scripts/beach_ball.gd`) floating at `(2.4, Water.LEVEL + 0.28, 7.6)` that rolls, spins realistically as it drifts, hops upward slightly when bumped by the swimmer, and bounces softly off pool walls.
- **Garden dragonflies.** Add lightweight procedural dragonflies (`scripts/garden_life.gd`) fluttering gently in figure-8 paths above the poolside hedges.

---

## 2. Design

| File | Action | Notes |
| --- | --- | --- |
| `scripts/input_actions.gd` | MODIFY | Register `sprint` (`KEY_SHIFT`, `JOY_AXIS_TRIGGER_LEFT` 1.0). |
| `scripts/swimmer.gd` | MODIFY | Support `sprint` speed boost and `start_diving_board_jump()` scripted arc + `is_diving_from_board()` + `diving_board_splashed` signal. |
| `scripts/swimmer_vfx.gd`, `scripts/audio/swimmer_audio.gd` | MODIFY | Trigger a big `SplashBurst` and dive splash audio when `Swimmer` enters the water from the diving board. |
| `scenes/main.tscn`, `scripts/main.gd` | MODIFY | Add `DivingBoardZone` (`Area3D`) at `(0.0, -0.1, -11.5)`, show prompt at surface, launch `Swimmer.start_diving_board_jump()` on `interact`. |
| `scripts/beach_ball.gd`, `scripts/garden_life.gd`, `scripts/poolside_props.gd` | CREATE / MODIFY | Add interactive `BeachBall` and fluttering `GardenLife` dragonflies to `PoolsideProps`. |
| `scripts/locale.gd`, `scenes/ui/pause_menu.tscn`, `scripts/ui/pause_menu.gd` | MODIFY | Localize diving board prompt and `Swim fast` (`Shift` / `LT`) in Controls & HUD. |

---

## 3. Acceptance criteria

- [x] Surfacing near the diving board displays the localized prompt and pressing `E` / `X` completes a smooth climb → spring → dive arc into the pool with splash VFX and audio before returning full player control.
- [x] Holding `Shift` / `LT` increases swim speed and stroke cadence smoothly above and below water.
- [x] `BeachBall` drifts, spins, hops subtly when bumped, and stays inside pool basin walls.
- [x] Four lightweight dragonflies flutter cleanly over the hedges with negligible GPU overhead.
- [x] Full `--autotest` verifies the diving board jump, swim dash, and beach ball impulse cleanly with zero errors or exit warnings.
