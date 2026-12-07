# TASK-016: Add SaveGame autoload and validated user://save.cfg persistence

**Feature**: FEAT-005 — Save progress
**Spec**: `sdd/specs/save-progress.spec.md`
**Issue**: #32
**Status**: done
**Priority**: high
**Effort**: S (< 2h)
**Depends-on**: none
**Assigned-to**: antigravity

---

## Context

Implements Module 1 of `FEAT-005` (`sdd/specs/save-progress.spec.md`). The game currently has no persistent progress store; `GameSettings` only manages player preferences in `user://settings.cfg`. Adding a dedicated `SaveGame` autoload establishes a versioned, encounter-keyed `ConfigFile` schema (`user://save.cfg`) that is safe against missing or corrupted files, decoupled from scene node paths, isolated during `--autotest`, and ready for future encounters (`FEAT-007`).

---

## Scope

- Create `scripts/save_game.gd` and register it as the `SaveGame` autoload in `project.godot` (after `GameSettings` and before `UiSounds`).
- Implement versioned `ConfigFile` persistence (`[save] version=1`, `[encounters] <id>="<state>"`) using strict validation mirroring `scripts/game_settings.gd`.
- Expose a plain-data API decoupled from scene nodes:
  - `enum LoadMode { NEW, CONTINUE }`
  - `get_save_path() -> String`
  - `load_save() -> void`
  - `has_save() -> bool`
  - `get_encounter_state(encounter_id: StringName) -> String`
  - `set_encounter_state(encounter_id: StringName, state: String) -> void`
  - `clear_save() -> void`
  - `prepare_new_swim() -> void`, `prepare_continue() -> void`, `consume_load_mode() -> LoadMode`
- Handle missing, empty, malformed, unknown-version, and invalid-state save files gracefully with `push_warning` and safe fallback to empty state (`has_save() == false`).
- Isolate `--autotest` runs to `user://autotest_save.cfg` (cleaned up on startup and shutdown) so automated tests never read, overwrite, or delete the player's real `user://save.cfg`.
- Never read, modify, or delete `user://settings.cfg`.

**Out of scope:**

- Title screen UI (**Continue**, **New swim**, confirmation card) and gameplay state restoration (belongs to `TASK-017`).
- Multiple save slots or swimmer coordinate saving (out of scope in `FEAT-005`).

---

## Files

| File | Action | Description |
| --- | --- | --- |
| `scripts/save_game.gd` | CREATE | `SaveGame` autoload managing validated `user://save.cfg` persistence, load-mode handoff, and `--autotest` path isolation. |
| `project.godot` | MODIFY | Register `SaveGame="*res://scripts/save_game.gd"` under `[autoload]`. |

---

## Codebase Contract

> Use these references exactly. If you need something that is not listed,
> check the code first and add it here.

### Exists (verified at commit f7f45a1)

```gdscript
# project.godot:22-26
[autoload]

InputActions="*res://scripts/input_actions.gd"
GameSettings="*res://scripts/game_settings.gd"
UiSounds="*res://scripts/ui_sounds.gd"

# scripts/game_settings.gd:6, 53-86
const PATH := "user://settings.cfg"
func load_settings() -> void: # ConfigFile load + validation pattern to mirror
func save_settings() -> void: # ConfigFile write + push_warning on error

# scripts/title_screen.gd:11
if "--autotest" in OS.get_cmdline_user_args():
```

### Does not exist (do not reference)

- ~~`SaveGame` autoload or `scripts/save_game.gd`~~: created by this task.
- ~~`ContinueButton` or `ConfirmNewSwimCard`~~: created by `TASK-017`.
- ~~`Bracelet.restore_collected()` or `BraceletOwner.restore_returned()`~~: created by `TASK-017`.
- ~~`[swimmer]` position/yaw persistence~~: out of scope.

---

## Implementation notes

- Valid encounter states are `"looking"`, `"carrying"`, and `"returned"`. Default unknown/missing encounter IDs to `"looking"`.
- Consider a save active (`has_save() == true`) only when at least one stored encounter has a state other than `"looking"`.
- If `set_encounter_state()` leaves all encounters in `"looking"`, call `clear_save()` rather than writing an empty save file.
- Use `DirAccess.remove_absolute(ProjectSettings.globalize_path(get_save_path()))` inside `clear_save()`, checking `FileAccess.file_exists(path)` first so removing a missing file never emits an error.
- Keep `SaveGame` completely independent of `Main`, `TitleScreen`, `Bracelet`, and `BraceletOwner`.

---

## Acceptance criteria

- [x] `SaveGame` is registered in `project.godot` and loads cleanly at startup without errors or warnings when `user://save.cfg` does not exist.
- [x] Setting `fish_bracelet` to `"carrying"` and `"returned"` persists `[save] version=1` and `[encounters] fish_bracelet=...` to disk, and reloading `SaveGame` reads the same states back.
- [x] `clear_save()` removes the save file and resets `has_save()` to `false` without touching `user://settings.cfg`.
- [x] Missing, empty, syntactically corrupted, unknown-version, or invalid-state save files emit a warning and fall back cleanly to `has_save() == false`.
- [x] Running with `--autotest` uses an isolated save path (`user://autotest_save.cfg`) cleaned up on exit and never touches a player's `user://save.cfg`.
- [x] `godot --headless --path . --import` finishes without errors.
- [x] Playtest below passes.

---

## Playtest on Ubuntu

1. Run `godot --headless --path . --import` and confirm exit code `0` with no errors.
2. Run a standalone verification probe script testing: clean startup without save file, persisting `"carrying"` and `"returned"`, reloading from disk, `clear_save()` (leaving `user://settings.cfg` untouched), corrupt/unknown-version/invalid-state fallback, `prepare_continue()` / `consume_load_mode()`, and `--autotest` path isolation.
3. Launch `godot --path . --always-on-top -- --autotest --shots=<temp-folder>` and confirm the full existing encounter still passes cleanly at ~60 FPS on Intel Iris 540 with zero exit warnings and no leftover `user://autotest_save.cfg`.

---

## Instructions for the implementer

1. Read the whole spec (`sdd/specs/save-progress.spec.md`).
2. Check that every task in `Depends-on` is in `sdd/tasks/completed/`.
3. Check the Codebase Contract against the code; update it before coding if something changed.
4. Set `Status: in-progress` and `Assigned-to`.
5. Create the branch `feat/TASK-016-persist-save-game-state` from `main`.
6. Implement only the scope. Record extra work as a new task.
7. Check the acceptance criteria and run the playtest.
8. Move this file to `sdd/tasks/completed/` and fill in the completion note.
9. Open a pull request to `main` with `Closes #<N>`.

---

## Completion note

**Completed by**: antigravity
**Date**: 2026-12-07
**Commits**: see PR for `feat/TASK-016-persist-save-game-state`
**Playtest results**:
- `godot --headless --path . --import` exited `0` with no errors.
- Standalone `SaveGame` probe verified clean missing-file startup, versioned `[save] version=1` + `[encounters]` persistence and reload (`carrying`, `returned`, multi-encounter forward compatibility, automatic file removal when all encounters return to `looking`), `clear_save()` leaving `user://settings.cfg` untouched, warning + safe fallback for empty/corrupt/unknown-version/invalid-state files, `LoadMode` handoff (`prepare_continue()` → `consume_load_mode()`), and `--autotest` isolation (`user://autotest_save.cfg` removed on exit, real `user://save.cfg` untouched).
- Graphical `--autotest` on Ubuntu (Intel Iris Graphics 540, Vulkan 1.4 Forward+) completed the full encounter at **60 FPS** with zero exit warnings and no leftover `autotest_save.cfg`; inspected captured screenshots (`01_start_surface.png`, `08_encounter_complete.png`).
**Deviations from the spec**: Added optional `--save-path=<path>` command-line override in `SaveGame` for deterministic standalone/graphical save probes without touching a player's real `user://save.cfg`.
