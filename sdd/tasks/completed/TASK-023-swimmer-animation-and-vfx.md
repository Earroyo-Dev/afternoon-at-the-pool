# TASK-023: Animate player swimmer limbs and add bubble/splash water particles

**Feature**: FEAT-009 — Swimmer animation and water particles
**Spec**: `sdd/specs/swim-feel.spec.md`
**Issue**: #46
**Status**: done
**Priority**: high
**Effort**: M (2–4h)
**Depends-on**: none
**Assigned-to**: antigravity

---

## Context

Implements `FEAT-009` (`sdd/specs/swim-feel.spec.md`) so the swimmer visibly kicks and strokes in sync with movement and releases rising underwater bubbles, surface wake droplets, and dive/resurface splash bursts.

---

## Scope

- Update `scenes/swimmer.tscn` to parent `LeftLeg`, `RightLeg`, `LeftArm`, `RightArm` under hip/shoulder pivot nodes and attach `SwimmerVfx`.
- Update `scripts/swimmer.gd` with smooth idle, surface freestyle, and underwater breaststroke limb animations and gentle torso roll.
- Create `scripts/swimmer_vfx.gd` with lightweight `CPUParticles3D` (`BubbleTrail`, `SurfaceWake`, `SplashBurst`) synchronized with `Swimmer` state and `SwimmerAudio.cue_played`.
- Verify `godot --headless --path . --import` and full 2-encounter `--autotest` at ~60 FPS on Intel Iris 540.

---

## Acceptance criteria

- [x] Swimmer arms, legs, and subtle torso roll animate across idle, surface swim, and underwater dive without breaking collision or orientation.
- [x] Underwater bubbles, surface wake droplets, and dive/resurface splash bursts trigger accurately and freeze when paused.
- [x] `godot --headless --path . --import` and full 2-encounter `--autotest` pass at ~60 FPS on Intel Iris 540 with zero errors or warnings.

---

## Completion note

**Completed by**: antigravity
**Date**: 2026-12-14
**Commits**: see PR for `feat/TASK-023-swimmer-animation-and-vfx`
**Playtest results**:
- `godot --headless --path . --import` exited `0` with zero errors.
- Full 2-encounter `--autotest` passed at **60 FPS** on Intel Iris 540 with zero exit warnings; inspected `03_at_goggles.png` and `07_at_bracelet.png` confirming articulated limb poses and rising pearlescent underwater bubble trails.
**Deviations from the spec**: none.
