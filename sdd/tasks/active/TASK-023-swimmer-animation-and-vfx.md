# TASK-023: Animate player swimmer limbs and add bubble/splash water particles

**Feature**: FEAT-009 — Swimmer animation and water particles
**Spec**: `sdd/specs/swim-feel.spec.md`
**Issue**: #46
**Status**: in-progress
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

- [ ] Swimmer arms, legs, and subtle torso roll animate across idle, surface swim, and underwater dive without breaking collision or orientation.
- [ ] Underwater bubbles, surface wake droplets, and dive/resurface splash bursts trigger accurately and freeze when paused.
- [ ] `godot --headless --path . --import` and full 2-encounter `--autotest` pass at ~60 FPS on Intel Iris 540 with zero errors or warnings.

---

## Completion note

*(Fill in when finished.)*

**Completed by**:
**Date**: YYYY-MM-DD
**Commits**:
**Playtest results**:
**Deviations from the spec**:
