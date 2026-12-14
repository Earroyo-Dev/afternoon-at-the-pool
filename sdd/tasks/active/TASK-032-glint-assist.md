# Task: Add optional Glint Assist setting for relaxed treasure hunting

**Task ID**: TASK-032
**Feature**: FEAT-018 ([`sdd/specs/glint-assist.spec.md`](../../specs/glint-assist.spec.md))
**Issue**: #64
**Status**: in-progress
**Assigned-to**: Antigravity
**Depends-on**: none

---

## Goal

Add the persisted `glint_assist` accessibility toggle in `GameSettings` and `SettingsMenu`, wired live to all `LostItem` instances (`Glint`, `GlintLight`, and `GlintAudio`).

## Acceptance criteria

- [ ] `GameSettings.glint_assist` defaults to `false` and persists cleanly.
- [ ] `LostItem` boosts glint shimmer scale, light range/energy, and audio reach live when `glint_assist` is enabled.
- [ ] `SettingsMenu` fits comfortably inside 1280×720 in English and Spanish with zero clipping.
- [ ] `tools/autotest.gd` verifies `LostItem` responds cleanly to `glint_assist`.
