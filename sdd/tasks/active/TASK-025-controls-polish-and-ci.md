# TASK-025: Add gamepad sensitivity, Pause Controls overlay, and GitHub Actions CI

**Feature**: FEAT-011 — Controls polish and GitHub Actions CI
**Spec**: `sdd/specs/polish-and-ci.spec.md`
**Issue**: #50
**Status**: in-progress
**Priority**: high
**Effort**: M (2–4h)
**Depends-on**: none
**Assigned-to**: antigravity

---

## Context

Implements `FEAT-011` (`sdd/specs/polish-and-ci.spec.md`): adds persisted gamepad look sensitivity in a clean two-column `SettingsMenu`, adds an in-game **Controls** reference overlay to `PauseMenu`, and adds a GitHub Actions CI workflow validating scripts, assets, and Godot 4.7.2 headless import.

---

## Acceptance criteria

- [ ] `GameSettings.gamepad_sensitivity` persists cleanly in `user://settings.cfg`, validates bounds `[1.0, 5.0]`, and updates `CameraRig.stick_speed` live.
- [ ] Two-column `SettingsMenu` and `PauseMenu` **Controls** overlay render cleanly with zero clipping at 1280×720 (screenshots inspected) and support keyboard, mouse, gamepad, and `UiSounds`.
- [ ] `.github/workflows/ci.yml` passes cleanly on GitHub Actions.
- [ ] `godot --headless --path . --import` and full 3-encounter `--autotest` pass at ~60 FPS on Intel Iris 540.

---

## Completion note

*(Fill in when finished.)*

**Completed by**:
**Date**: YYYY-MM-DD
**Commits**:
**Playtest results**:
**Deviations from the spec**:
