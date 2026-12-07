# TASK-017: Add Continue / New swim confirmation and silent swim restoration

**Feature**: FEAT-005 — Save progress
**Spec**: `sdd/specs/save-progress.spec.md`
**Issue**: #33
**Status**: done
**Priority**: high
**Effort**: M (2–4h)
**Depends-on**: TASK-016
**Assigned-to**: antigravity

---

## Context

Implements Module 2 of `FEAT-005` (`sdd/specs/save-progress.spec.md`). Builds on the `SaveGame` autoload from `TASK-016` to save progress automatically on bracelet pickup and handover, present **Continue** and **New swim** (with inline confirmation) on `TitleScreen` when saved progress exists, restore `CARRYING` and `RETURNED` silently at the calm south-end surface `(0, -0.1, 9)`, cover the save/load flow in automated verification, and document saving in `README.md`.

---

## Scope

- Add silent restoration helpers:
  - `Bracelet.restore_collected() -> void` in `scripts/bracelet.gd` (hides bracelet, stops `GlintLight` and `GlintAudio`, disables monitoring without audio cues).
  - `BraceletOwner.restore_returned() -> void` in `scripts/bracelet_owner.gd` (shows bracelet on her wrist in her steady happy pose without the initial celebratory hop).
- Update `scenes/title_screen.tscn` and `scripts/title_screen.gd`:
  - Add `%ContinueButton` above `%PlayButton` inside `Menu/Card/Content/Buttons`.
  - When `SaveGame.has_save()` is `false`: hide `%ContinueButton`, set `%PlayButton.text = "Play"`, focus `%PlayButton`.
  - When `SaveGame.has_save()` is `true`: show `%ContinueButton` (focused by default), set `%PlayButton.text = "New swim"`.
  - Adjust `Menu/Card` vertical offsets so all 4 buttons fit cleanly at 1280×720 without clipping.
  - Add `%ConfirmNewSwimCard` (in group `menu_audio`, hidden by default) styled with `pool_menu_theme.tres`: heading `"Start a new swim?"`, body `"This clears your saved progress. Settings are kept."`, `%ConfirmNewSwimButton` (`"Start new swim"`), and `%CancelNewSwimButton` (`"Cancel"`, focused by default). Handle `ui_cancel` to dismiss the confirmation and return focus to `%PlayButton`.
  - When `SaveGame.get_encounter_state(&"fish_bracelet") == "returned"`, call `$PoolEnvironment/BraceletOwner.restore_returned()` so the distant swimmer on the title screen reflects the returned bracelet.
- Update `scripts/main.gd`:
  - Consume `SaveGame.consume_load_mode()` in `_ready()`; on `CONTINUE`, silently restore `CARRYING` or `RETURNED` without playing pickup/return/complete chimes or opening `EncounterComplete`, while keeping the swimmer at the default calm spawn `(0, -0.1, 9)`.
  - Autosave `"carrying"` in `_pick_up_bracelet()` and `"returned"` in `_return_bracelet()`.
- Update `tools/autotest.gd` to assert `SaveGame` state transitions (`has_save() == false` → `"carrying"` persisted → `"returned"` persisted) on the isolated `--autotest` save path.
- Update `README.md` to document automatic saving, **Continue** / **New swim** (with confirmation), `user://save.cfg`, and Milestone #4 (*Save Progress*).

**Out of scope:**

- Multiple save slots, swimmer coordinate persistence, or music (`FEAT-006`) / additional swimmers (`FEAT-007`).

---

## Files

| File | Action | Description |
| --- | --- | --- |
| `scenes/title_screen.tscn` | MODIFY | Add `ContinueButton` and `ConfirmNewSwimCard`; ensure vertical fit for 4 title buttons at 1280×720. |
| `scripts/title_screen.gd` | MODIFY | Toggle **Play** vs **Continue** / **New swim**, handle confirmation card + `ui_cancel`, wire `SaveGame` load mode, and reflect returned bracelet on distant owner. |
| `scripts/bracelet.gd` | MODIFY | Add `restore_collected() -> void`. |
| `scripts/bracelet_owner.gd` | MODIFY | Add `restore_returned() -> void`. |
| `scripts/main.gd` | MODIFY | Restore saved encounter state silently on `CONTINUE` and autosave on pickup and handover. |
| `tools/autotest.gd` | MODIFY | Assert autosave transitions on the isolated `--autotest` save path. |
| `README.md` | MODIFY | Document automatic saving, **Continue** / **New swim**, `user://save.cfg`, and Milestone #4. |

---

## Codebase Contract

> Use these references exactly. If you need something that is not listed,
> check the code first and add it here.

### Exists (verified at commit f7f45a1, plus TASK-016 outputs)

```gdscript
# scripts/save_game.gd (created by TASK-016)
# Autoload SaveGame: LoadMode { NEW, CONTINUE }, has_save(), get_encounter_state(id),
# set_encounter_state(id, state), clear_save(), prepare_new_swim(), prepare_continue(), consume_load_mode()

# scripts/title_screen.gd:10-46
const POOL_SCENE := "res://scenes/main.tscn"
func _ready() -> void:                # "--autotest" calls _start_game.call_deferred(); connects %PlayButton, %SettingsButton, %QuitButton
func _open_settings() -> void:        # hides %Card, opens %SettingsMenu
func _return_from_settings() -> void: # shows %Card, focuses %SettingsButton
func _start_game() -> void:           # get_tree().change_scene_to_file(POOL_SCENE)

# scenes/title_screen.tscn:20-71
# Menu/Card (PanelContainer, unique_name_in_owner, groups=["menu_audio"], offset_top=-209, offset_bottom=209, offset_right=335)
# Menu/Card/Content/Buttons (VBoxContainer): PlayButton, SettingsButton, QuitButton
# Menu/SettingsMenu (unique_name_in_owner, visible=false)

# scripts/ui_sounds.gd:4-5, 40-87
# Any Control in group "menu_audio" gets menu focus/hover/accept cues and suppresses initial focus tick on open frame.

# scripts/bracelet.gd:27-46
func is_collected() -> bool:
func stop_cues() -> void:
func collect() -> void:

# scripts/bracelet_owner.gd:63-77
func has_bracelet_returned() -> bool:
func show_bracelet_returned() -> void:

# scripts/main.gd:7-126
enum State { LOOKING, CARRYING, RETURNED }
func _ready() -> void:
func _pick_up_bracelet() -> void:
func _return_bracelet() -> void:
func _open_encounter_complete() -> void:

# tools/autotest.gd:41-193
func _run() -> void:

# README.md:13-16, 74-78
# Development status milestone links + --uninstall note preserving settings.cfg
```

### Does not exist (do not reference)

- ~~`ContinueButton` or `ConfirmNewSwimCard` in `scenes/title_screen.tscn`~~: created by this task.
- ~~`Bracelet.restore_collected()` or `BraceletOwner.restore_returned()`~~: created by this task.
- ~~Swimmer coordinate saving~~: out of scope.

---

## Implementation notes

- In `BraceletOwner.restore_returned()`, set `_bracelet_returned = true`, `_celebrate_time = 1.5` (past the 1.5 s hop window), `_returned_bracelet.visible = true`, and apply the steady torso/shoulder pose immediately so the very first rendered frame shows her wearing the bracelet calmly.
- In `TitleScreen`, ensure `--autotest` still calls `SaveGame.prepare_new_swim()` before `_start_game.call_deferred()` so `--autotest` always runs a full fresh encounter cleanly.
- Keep `%SettingsMenu` and `%ConfirmNewSwimCard` mutually exclusive with `%Card`, and ignore `ui_cancel` when `%SettingsMenu.is_visible_in_tree()` is `true` so `SettingsMenu` keeps owning Escape/B while open.
- Verify screenshots of `TitleScreen` (without save, with save, and with `ConfirmNewSwimCard` open) at 1280×720 to confirm clean spacing and no clipping.

---

## Acceptance criteria

- [x] Picking up the bracelet saves `fish_bracelet="carrying"` and returning it saves `fish_bracelet="returned"` automatically to `user://save.cfg`.
- [x] `TitleScreen` shows **Play**, **Settings**, **Quit** when no save exists, and **Continue** (focused), **New swim**, **Settings**, **Quit** when saved progress exists, with `UiSounds` working and no spurious initial focus tick.
- [x] Clicking **New swim** with a save opens **Start a new swim?** with **Cancel** focused; **Cancel** or `ui_cancel` preserves the save; **Start new swim** clears `user://save.cfg`, starts a fresh encounter, and preserves `user://settings.cfg`.
- [x] **Continue** starts floating calmly at `(0, -0.1, 9)` and restores `CARRYING` (hidden bracelet, silent `GlintAudio`, visible `CarryingLabel`, handover works) or `RETURNED` (bracelet on girl's wrist on both title and pool, no replayed chimes, no `EncounterComplete` card).
- [x] `godot --headless --path . --import` finishes without errors.
- [x] `godot --path . --always-on-top -- --autotest --shots=<temp-folder>` and the exported Linux binary both pass on Ubuntu without modifying any real `user://save.cfg`.
- [x] `README.md` documents automatic saving, **Continue** / **New swim**, and `user://save.cfg`.
- [x] Playtest below passes.

---

## Playtest on Ubuntu

1. Run `godot --headless --path . --import` and confirm zero errors.
2. Run a graphical save/reload probe covering: missing/corrupt save fallback (**Play**), pickup → **Continue** (`CARRYING` restored silently at `(0, -0.1, 9)` + handover), **Continue** (`RETURNED` restored silently + distant owner on title), and **New swim** confirmation (**Cancel** / `ui_cancel` keeps save; **Start new swim** clears save while preserving `user://settings.cfg`), capturing and inspecting screenshots at 1280×720.
3. Run `godot --path . --always-on-top -- --autotest --shots=<temp-folder>` and inspect screenshots; record FPS on Intel Iris 540.
4. Re-export the standalone Linux binary and verify `--autotest` passes from `build/linux/afternoon-at-the-pool.x86_64` with zero exit warnings and without touching any real `user://save.cfg`.
5. Human check remaining: verify keyboard, mouse, and gamepad navigation + `UiSounds` feel across **Continue**, **New swim**, and **Start a new swim?**.

---

## Instructions for the implementer

1. Read the whole spec (`sdd/specs/save-progress.spec.md`).
2. Check that `TASK-016` is in `sdd/tasks/completed/`.
3. Check the Codebase Contract against the code; update it before coding if something changed.
4. Set `Status: in-progress` and `Assigned-to`.
5. Create the branch `feat/TASK-017-continue-and-restore-swim-progress` from `main`.
6. Implement only the scope. Record extra work as a new task.
7. Check the acceptance criteria and run the playtest.
8. Move this file to `sdd/tasks/completed/` and fill in the completion note.
9. Open a pull request to `main` with `Closes #<N>`.

---

## Completion note

**Completed by**: antigravity
**Date**: 2026-12-07
**Commits**: see PR for `feat/TASK-017-continue-and-restore-swim-progress`
**Playtest results**:
- `godot --headless --path . --import` exited `0` with no errors.
- Graphical save/reload probe on Ubuntu (Intel Iris 540, Vulkan 1.4 Forward+, **60 FPS**, 6 screenshots inspected at 1280×720) verified: corrupt-save fallback to **Play**; **Continue** (focused) + **New swim** when save exists; **Start a new swim?** card with **Cancel** focused and `ui_cancel` preserving the save; silent **Continue** restore at `(0, -0.1, 9)` for both `CARRYING` (hidden bracelet, silent `GlintAudio`, visible `CarryingLabel`, zero chimes) and `RETURNED` (distant owner wearing bracelet on title screen and in pool, zero chimes, no `EncounterComplete` after 2.0 s); and confirmed **Start new swim** clearing the save, resetting to `LOOKING`, and leaving `user://settings.cfg` untouched.
- Full `--autotest` passed from source (**58 FPS**) and exported Linux binary `build/linux/afternoon-at-the-pool.x86_64` (**59 FPS**), asserting `fish_bracelet="carrying"` and `"returned"` persisted on `user://autotest_save.cfg`, zero exit warnings, no leftover autotest save file, and real `user://save.cfg` untouched.
- Human check remaining: live keyboard/mouse/gamepad + speaker feel across **Continue**, **New swim**, and **Start a new swim?**.
**Deviations from the spec**: none.
