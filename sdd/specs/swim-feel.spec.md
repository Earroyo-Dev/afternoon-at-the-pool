# Feature Specification: Swimmer animation and water particles

**Feature ID**: FEAT-009
**Date**: 2026-12-14
**Author**: Emmanuel Arroyo
**Status**: shipped (2026-12-14)
**GitHub**: Milestone #8 — *Swim Feel*
**Verified against**: commit 7da521d

---

## 1. Player experience

### Problem

The player's swimmer currently glides through the water with rigid arms and legs and no visual splash or bubble trail, even though `SwimmerAudio` already plays stroke, splash, and bubble sounds. Articulating the swimmer's limbs and adding lightweight water particles makes swimming feel tactile and alive.

### Goals

- **Articulated swimming animation.** Animate the player's arms, legs, and subtle torso roll: relaxed floating/treading while idle, alternating freestyle strokes and flutter kicks while swimming at the surface, and smooth breaststroke sweeps while moving underwater.
- **Synchronized water particles.**
  - Rising translucent underwater bubble trail while moving underwater.
  - Gentle frothy wake droplets while swimming at the surface.
  - Burst of splash droplets on dive and resurface synchronized directly with `SwimmerAudio.cue_played` (`&"dive"`, `&"resurface"`).
- **Lightweight performance.** Use low-poly `CPUParticles3D` spheres with shared materials so Intel Iris Graphics 540 stays at ~60 FPS and particles freeze cleanly when paused.

---

## 2. Design

| File | Action | Notes |
| --- | --- | --- |
| `scenes/swimmer.tscn` | MODIFY | Place `LeftHip`, `RightHip`, `LeftShoulder`, `RightShoulder` pivot nodes around existing limb meshes, and add `SwimmerVfx` child node. |
| `scripts/swimmer.gd` | MODIFY | Add `_animate_limbs(delta)` scaling limb motion smoothly by horizontal/underwater speed. |
| `scripts/swimmer_vfx.gd` | CREATE | Creates and drives lightweight `CPUParticles3D` (`BubbleTrail`, `SurfaceWake`, `SplashBurst`) linked to `Swimmer` and `SwimmerAudio.cue_played`. |

---

## 3. Acceptance criteria

- [x] Swimmer arms, legs, and subtle torso roll animate smoothly across idle, surface swim, and underwater dive without breaking collision or orientation.
- [x] Underwater bubbles, surface wake droplets, and dive/resurface splash bursts trigger accurately and freeze when paused.
- [x] `godot --headless --path . --import` and full 2-encounter `--autotest` pass at ~60 FPS on Intel Iris 540 with zero errors or exit warnings; screenshots inspected.
