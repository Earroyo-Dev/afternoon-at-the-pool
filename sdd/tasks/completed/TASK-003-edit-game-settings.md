# TASK-003: Adjust camera and display settings

**Feature**: FEAT-001 — Game shell
**Spec**: `sdd/specs/game-shell.spec.md`
**Issue**: #4
**Status**: done
**Priority**: high
**Effort**: M (2–4h)
**Depends-on**: TASK-001, TASK-002
**Assigned-to**: codex

---

## Context

Module 2 supplies one settings screen for the title and pause menus and wires preferences into the gameplay camera.

---

## Scope

Build the reusable settings controls, show current values on entry, apply edits through `GameSettings`, and emit `closed` on Back. Apply look and FOV preferences when the gameplay camera starts and when settings change.

**Out of scope:** Title and pause navigation, audio settings and control rebinding.

---

## Files

| File | Action | Description |
| --- | --- | --- |
| `scenes/ui/settings_menu.tscn` | Create | Five labeled controls and Back, with keyboard and gamepad focus. |
| `scripts/ui/settings_menu.gd` | Create | Read settings, handle edits and emit closed. |
| `scripts/camera_rig.gd` | Modify | Apply sensitivity, vertical inversion and camera FOV. |

---

## Codebase Contract

### Exists

Verified on `main` at `1ec528c` against the current working tree. `scripts/camera_rig.gd` exposes `mouse_sensitivity` and `stick_speed`; mouse input is gated by captured mouse mode in `_unhandled_input`. Stick look updates `yaw` and clamped `pitch` in `_physics_process`. `$Camera3D` is the gameplay camera. `GameSettings.changed` and stored values are supplied by TASK-002.

The new shared menu theme is `scenes/ui/pool_menu_theme.tres`. It uses built-in style boxes and the engine font.

### Does not exist at baseline

The checked prototype has no `scenes/ui/`, `scripts/ui/`, settings screen, or `closed` signal.

---

## Implementation notes

Use two sliders (sensitivity and FOV), three toggles (invert look, fullscreen and shadows) and Back. Keep the existing camera waterline and collision behavior. Restore values when the screen reopens and hand focus back to its caller. The title camera will keep its own framing.

---

## Acceptance criteria

- [ ] Players can reach and change all five settings and leave using mouse, keyboard or gamepad; Back and `ui_cancel` emit one close request.
- [ ] The gameplay camera responds to sensitivity, vertical inversion and FOV; FOV stays within 55–100°.
- [ ] Reopening the screen and restarting the game show the saved values.
- [ ] `godot --headless --path . --import` finishes without scene or script errors.
- [ ] The Ubuntu playtest passes; record any unavailable hardware checks.

---

## Playtest on Ubuntu

1. Launch the settings scene directly until a parent menu is available. Try every control and Back by keyboard, mouse and available gamepad. Start the pool with the saved settings, orbit above and below water, then compare views at both FOV limits. Verify fullscreen on Wayland and shadows in the pool.
2. Launch the normal game with `godot --path .`. Run `godot --path . --always-on-top -- --autotest --shots=<temporary-folder>` and inspect the captured frames. Keep the window visible on Wayland. Record FPS for any new scene.

---

## Instructions for the implementer

1. Read the whole spec.
2. Check that every task in `Depends-on` is in `sdd/tasks/completed/`.
3. Check the Codebase Contract against the code; update it before coding if something changed.
4. Set `Status: in-progress` and `Assigned-to`.
5. Create the branch `feat/TASK-003-edit-game-settings` from `main`.
6. Implement only the scope. Record extra work as a new task.
7. Check the acceptance criteria and run the playtest.
8. Move this file to `sdd/tasks/completed/` and fill in the completion note.
9. Open a pull request to `main` with `Closes #N` using the linked issue number. Wait for owner approval before merging.

---

## Completion note

**Completed by**: codex

**Date**: 2026-12-06

**Commits**: See this task branch and its pull request, based on `1554604`.

**Playtest results**: On Ubuntu the settings screen ran at 50 FPS on the Iris 540. Real control nodes received simulated keyboard, mouse and gamepad input. Verified Back, fullscreen, all five controls, inverted/normal mouse pitch and both FOV endpoints on the gameplay camera. Inspected the settings image and seven pool images from a virtual display after an occluded desktop replay stalled. Headless import passed. No physical controller was attached.
