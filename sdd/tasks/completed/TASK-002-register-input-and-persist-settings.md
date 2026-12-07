# TASK-002: Preserve swim controls and remember player settings

**Feature**: FEAT-001 — Game shell
**Spec**: `sdd/specs/game-shell.spec.md`
**Issue**: #3
**Status**: done
**Priority**: high
**Effort**: M (2–4h)
**Depends-on**: none
**Assigned-to**: codex

---

## Context

Module 1 makes controls and preferences available before any scene loads. Schedule after TASK-001 because both edit `scripts/main.gd`.

---

## Scope

Move input registration to `InputActions`. Implement `GameSettings` startup, validation, storage, `changed` notification, window mode and grouped lighting updates. Register both autoloads in `project.godot`.

**Out of scope:** Settings controls, camera preference bindings and showing a pause menu.

---

## Files

| File | Action | Description |
| --- | --- | --- |
| `scripts/input_actions.gd` | Create | Register existing bindings once, plus pause. |
| `scripts/game_settings.gd` | Create | Load, validate, apply and save preferences. |
| `project.godot` | Modify | Declare both autoloads. |
| `scripts/main.gd` | Modify | Remove the moved registration tables and methods. |

---

## Codebase Contract

### Exists

Verified on `main` at `1ec528c` against the current working tree. `scripts/main.gd:7–31` defines keyboard, gamepad axis and button tables; `_enter_tree()`, `_register_input_actions()` and `_ensure_action()` register physical keys with a 0.2 action deadzone. The right trigger is a positive axis for `dive`. `scripts/camera_rig.gd` defaults to sensitivity `0.003`; gameplay `Camera3D` uses a 70° FOV. After TASK-001 the sun is in `shadow_casters`.

### Does not exist at baseline

`project.godot` currently declares neither `[input]` nor `[autoload]`. There is no `pause` action, settings singleton or settings file contract in the prototype.

---

## Implementation notes

Register in the input autoload’s `_enter_tree()`. Bind Esc and gamepad Start to `pause`. Store all five values with `ConfigFile` under `[settings]` in `user://settings.cfg`. Default to sensitivity 0.003, normal vertical look, FOV 70° (55–100°), windowed and shadows on. Apply saved shadows to newly instanced suns as well as existing ones. Keep settings tests isolated from the player's real preferences.

---

## Acceptance criteria

- [x] All current keyboard, mouse and controller controls still work when gameplay is entered again.
- [x] The five preferences survive restart; missing, empty, malformed or invalid settings safely fall back to defaults.
- [x] Fullscreen and shadows apply immediately and persist across scene changes. `pause` is available before scenes load.
- [x] `godot --headless --path . --import` finishes without scene or script errors.
- [x] The Ubuntu playtest passes; record any unavailable hardware checks.

---

## Playtest on Ubuntu

1. Use the pool encounter to check movement, looking, diving and rising. With a temporary user-data directory, exercise the settings API or use a settings fixture, restart and inspect the applied window and shadows. Repeat with a missing or invalid config. Verify registration after scene re-entry; menu interaction is covered by later tasks.
2. Launch the normal game with `godot --path .`. Run `godot --path . --always-on-top -- --autotest --shots=<temporary-folder>` and inspect the captured frames. Keep the window visible on Wayland. Record FPS for any new scene.

---

## Instructions for the implementer

1. Read the whole spec.
2. Check that every task in `Depends-on` is in `sdd/tasks/completed/`.
3. Check the Codebase Contract against the code; update it before coding if something changed.
4. Set `Status: in-progress` and `Assigned-to`.
5. Create the branch `feat/TASK-002-register-input-and-persist-settings` from `main`.
6. Implement only the scope. Record extra work as a new task.
7. Check the acceptance criteria and run the playtest.
8. Move this file to `sdd/tasks/completed/` and fill in the completion note.
9. Open a pull request to `main` with `Closes #N` using the linked issue number. Wait for owner approval before merging.

---

## Completion note

**Completed by**: codex

**Date**: 2026-12-06

**Commits**: See this task branch and its pull request, based on `d79c63d`.

**Playtest results**: Headless import, windowed pool launch, and seven inspected discovery frames passed. Isolated settings tests verified defaults, persistence across launches, invalid values, shadow updates on scene re-entry, and single Esc/Start bindings. Two earlier graphical runs stalled while occluded; a visible fixed-step replay completed. Physical controller input was unavailable.
