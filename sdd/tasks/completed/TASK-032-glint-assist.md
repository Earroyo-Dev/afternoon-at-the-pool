# Task: Add optional Glint Assist setting for relaxed treasure hunting

**Task ID**: TASK-032
**Feature**: FEAT-018 ([`sdd/specs/glint-assist.spec.md`](../../specs/glint-assist.spec.md))
**Issue**: #64
**Status**: completed (2026-12-14)
**Assigned-to**: Antigravity
**Depends-on**: none

---

## Goal

Add the persisted `glint_assist` accessibility toggle in `GameSettings` and `SettingsMenu`, wired live to all `LostItem` instances (`Glint`, `GlintLight`, and `GlintAudio`).

## Acceptance criteria

- [x] `GameSettings.glint_assist` defaults to `false` and persists cleanly.
- [x] `LostItem` boosts glint shimmer scale, light range/energy, and audio reach live when `glint_assist` is enabled.
- [x] `SettingsMenu` fits comfortably inside 1280×720 in English and Spanish with zero clipping.
- [x] `tools/autotest.gd` verifies `LostItem` responds cleanly to `glint_assist`.

## Completion note

Added persisted `glint_assist` preference in `GameSettings`, live shimmer/light/audio range scaling in `LostItem`, and localized **Glint assist** (`Asistencia de destello`) toggle in `SettingsMenu` (`760×591` centered at `(260, 64)` in EN/ES). Verified visually and via full 5-encounter `--autotest`.
