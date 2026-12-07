# TASK-008: Return the bracelet and complete the encounter

**Feature**: FEAT-002 — Return the bracelet
**Spec**: `sdd/specs/return-the-bracelet.spec.md`
**Issue**: #14
**Status**: done
**Priority**: high
**Effort**: M (2–4h)
**Depends-on**: TASK-006, TASK-007
**Assigned-to**: antigravity

---

## Context

Implements Module 3 of `FEAT-002`, closing the First Playable encounter loop. Lets the swimmer hand the bracelet back to its owner at the surface, plays her thank-you line and visible reaction wearing the bracelet, opens the encounter-complete card (**Return to title** and **Keep swimming**), handles pause/double-tap/reset edge cases, updates `README.md`, and completes the end-to-end `autotest.gd` verification.

---

## Scope

- Show `"Press E / X to give the bracelet"` on `HUD/PromptLabel` when the swimmer is engaged at the surface with `BraceletOwner` in `State.CARRYING`.
- Handle `interact` in `State.CARRYING` beside `BraceletOwner` at the surface: atomically transition to `State.RETURNED` (ignoring double-presses), hide `HUD/CarryingLabel` and `HUD/PromptLabel`, display `returned_line` from `bracelet_owner.tres`, and call `BraceletOwner.show_bracelet_returned()`.
- Implement `show_bracelet_returned()` in `scenes/bracelet_owner.tscn` / `scripts/bracelet_owner.gd`: stop wrist-rubbing, reveal `ReturnedBracelet` (orange cord + blue fish bead) on her wrist, and switch her posture/arms into a visible celebratory reaction.
- Create `scenes/ui/encounter_complete.tscn` and `scripts/ui/encounter_complete.gd` using `scenes/ui/pool_menu_theme.tres`, offering **Return to title** (default focus) and **Keep swimming**, positioned so the swimmer and poolside girl stay visible.
- Open `EncounterComplete` after a pause-safe reaction beat (`~1.8s` accumulated in `Main._process`), disabling `Swimmer.controls_enabled` while the card is open so `Space` / `A` / arrows drive UI focus without moving the swimmer, and re-enabling swimming in `State.RETURNED` when **Keep swimming** is chosen (showing `after_return_line` if re-approached at the surface).
- Coordinate `PauseMenu` resume with `EncounterComplete` so pausing and resuming while the card is visible keeps `Input.mouse_mode = Input.MOUSE_MODE_VISIBLE` and restores button focus, and verify starting a new swim from `TitleScreen` resets all state cleanly.
- Update the `Development status` section of `README.md` to reflect that the full First Playable encounter can now be completed.
- Extend `tools/autotest.gd` to hand over the bracelet (including a rapid second `interact` tap to test idempotency), capture `07_bracelet_returned` and `08_encounter_complete`, and verify all completion states.

**Out of scope:**

- Saving completion across launches, audio, additional lost items, or additional swimmers.

---

## Files

| File | Action | Description |
| --- | --- | --- |
| `scenes/bracelet_owner.tscn` | MODIFY | Complete `ReturnedBracelet` wrist mesh and celebratory return pose nodes. |
| `scripts/bracelet_owner.gd` | MODIFY | Implement `show_bracelet_returned()` stopping wrist-rubbing and showing happy reaction. |
| `scenes/ui/encounter_complete.tscn` | CREATE | Encounter-complete card styled with `pool_menu_theme.tres` (`ReturnToTitleButton`, `KeepSwimmingButton`). |
| `scripts/ui/encounter_complete.gd` | CREATE | Open/close logic, focus management, and signals (`return_to_title_requested`, `keep_swimming_requested`). |
| `scenes/main.tscn` | MODIFY | Instance `EncounterComplete` inside `HUD`. |
| `scripts/main.gd` | MODIFY | Handle handover, reaction beat timer, `EncounterComplete` flow, and post-return surface line. |
| `scripts/swimmer.gd` | MODIFY | Add `controls_enabled := true` guard so menu navigation does not drive swimming while `EncounterComplete` is open. |
| `scripts/ui/pause_menu.gd` | MODIFY | Emit `resumed` (or preserve modal cursor state) when closing pause over `EncounterComplete`. |
| `tools/autotest.gd` | MODIFY | Complete the encounter autotest through `07_bracelet_returned` and `08_encounter_complete`. |
| `README.md` | MODIFY | Update `Development status` to describe picking up and returning the bracelet. |

---

## Codebase Contract

> Use these references exactly. If you need something that is not listed,
> check the code first and add it here.

### Exists

Verified on `main` at `b8bd0f4` (plus `TASK-006` and `TASK-007` additions):

```gdscript
# scenes/ui/pool_menu_theme.tres — shared Theme (PanelContainer, Button, focus border styles)

# scenes/ui/pause_menu.tscn & scripts/ui/pause_menu.gd:12-48
# PauseMenu (CanvasLayer, process_mode = 3, layer = 4)
func _pause() -> void:        # get_tree().paused = true; MOUSE_MODE_VISIBLE; show(); %ResumeButton.grab_focus()
func _resume() -> void:       # hide(); get_tree().paused = false; MOUSE_MODE_CAPTURED
func _quit_to_title() -> void:# get_tree().paused = false; change_scene_to_file("res://scenes/title_screen.tscn")

# scripts/swimmer.gd:34-61
func _physics_process(delta: float) -> void: # reads move_left/right/forward/back and dive/rise directly from Input

# scripts/camera_rig.gd:51-55
func _unhandled_input(event: InputEvent) -> void: # ignores mouse motion when Input.mouse_mode != MOUSE_MODE_CAPTURED

# scripts/title_screen.gd:10-13
func _ready() -> void: # when "--autotest" is in OS.get_cmdline_user_args(), immediately calls _start_game.call_deferred()

# Provided by TASK-006 and TASK-007:
# InputActions action "interact" (KEY_E, JOY_BUTTON_X)
# Main: enum State { LOOKING, CARRYING, RETURNED }, HUD/DiscoveryLabel, HUD/PromptLabel, HUD/CarryingLabel
# PoolEnvironment/BraceletOwner: dialogue (EncounterDialogue), swimmer_engaged_at_surface, swimmer_disengaged
```

### Does not exist (do not reference)

- ~~`scenes/ui/encounter_complete.tscn`, `scripts/ui/encounter_complete.gd`~~ (created by this task)
- ~~Persistent save state for completed encounters~~ (out of scope)
- ~~Audio cues or fanfare~~ (out of scope)

---

## Implementation notes

- Accumulate the post-handover reaction beat (`~1.8s`) inside `Main._process(delta)` rather than `get_tree().create_timer(1.8)` (whose default `process_always = true` in Godot 4 keeps ticking while `get_tree().paused` is `true`).
- When `_swimmer.controls_enabled` is `false`, still allow buoyant/surface settling (`horizontal = Vector3.ZERO`, `vertical_input = 0.0`) so the swimmer floats naturally beside the coping without drifting from button presses (`Space` / `A` / arrow keys).
- Because `title_screen.gd` auto-enters `main.tscn` whenever `--autotest` is passed on the command line, finish `autotest.gd` after verifying `08_encounter_complete` (`EncounterComplete.visible` and `%ReturnToTitleButton.has_focus()`), and test **Return to title** → **Play** interactively / in a non-`--autotest` probe.

---

## Acceptance criteria

- [x] Approaching the girl at the surface while carrying the bracelet shows `"Press E / X to give the bracelet"`, and pressing `E` or gamepad `X` hands it over once (rapid second presses are ignored).
- [x] On handover, the carrying HUD indicator clears, the girl speaks her thank-you line from `bracelet_owner.tres`, stops rubbing her wrist, wears the bracelet on her wrist, and shows a visible celebratory reaction.
- [x] After a brief pause-safe beat, the **Encounter complete** card opens with **Return to title** focused and **Keep swimming** available, navigable by mouse, keyboard, and gamepad without moving the swimmer.
- [x] Choosing **Keep swimming** closes the card, recaptures the mouse, and lets the player keep swimming in `RETURNED` state (with the girl wearing the bracelet and no handover prompt); choosing **Return to title** returns to the live title screen, where **Play** starts a completely reset encounter (`LOOKING`, glinting bracelet on the floor, girl rubbing her bare wrist).
- [x] Pausing and resuming during the reaction beat or while `EncounterComplete` is open preserves timing, cursor visibility, and button focus.
- [x] `README.md` reflects the completed encounter loop, `tools/autotest.gd` captures `01` through `08_encounter_complete` without errors, and `godot --headless --path . --import` succeeds.
- [x] Playtest below passes on Ubuntu.

---

## Playtest on Ubuntu

1. Run `godot --headless --path . --import`.
2. Launch `godot --path .`, press **Play**, pick up the bracelet underwater, surface beside the girl, and press **E** twice rapidly: confirm the carrying indicator disappears, she wears the bracelet and reacts happily, and her reply appears once.
3. Press **Esc** during the short beat before the card opens, confirm the timer pauses, resume, and confirm **Encounter complete** opens with **Return to title** focused. Record FPS on the completion view on the Intel Iris 540.
4. Press **Esc** while **Encounter complete** is open, press **Resume**, and verify the cursor stays visible and button focus works with keyboard, mouse, and simulated/physical gamepad.
5. Select **Keep swimming**, swim away and back to the girl at the surface to verify the post-return state, then use **Pause → Quit to title → Play** to start another run, complete it again, and return via **Return to title → Play** to verify everything resets cleanly.
6. Run `godot --path . --always-on-top -- --autotest --shots=<temporary-folder>` in a visible window and inspect all captured frames (`01` through `08_encounter_complete`).

---

## Instructions for the implementer

1. Read the whole spec (`sdd/specs/return-the-bracelet.spec.md`).
2. Check that every task in `Depends-on` is in `sdd/tasks/completed/`.
3. Check the Codebase Contract against the code; update it before coding if something changed.
4. Set `Status: in-progress` and `Assigned-to`.
5. Create the branch `feat/TASK-008-return-the-bracelet` from `main`.
6. Implement only the scope. Record extra work as a new task.
7. Check the acceptance criteria and run the playtest.
8. Move this file to `sdd/tasks/completed/` and fill in the completion note.
9. Open a pull request to `main` with `Closes #14`.

---

## Completion note

**Completed by**: antigravity
**Date**: 2026-12-07
**Commits**: See branch `feat/TASK-008-return-the-bracelet` and its pull request, stacked on `feat/TASK-007-meet-the-bracelet-owner` (`9ac6e1a`).
**Playtest results**: Imported (`godot --headless --path . --import`) and launched cleanly in Godot 4.7.2 on Ubuntu Wayland (`Intel Iris Graphics 540`, 1280×720). Inspected all ten rendered autotest screenshots (`01_start_surface` through `08_encounter_complete`): `06_owner_carrying.png` shows *“Did you find my fish?”* and `"Press E / X to give the bracelet"`, `07_bracelet_returned.png` confirms `"Carrying: Fish bracelet"` clears while the girl raises her arms wearing the orange-and-blue fish bracelet and replies *“My blue fish! Thank you—I thought it was gone for good.”*, and `08_encounter_complete.png` shows the left-aligned `Encounter complete` card with **Return to title** focused and **Keep swimming** below while keeping both characters in view. Verified that pausing during the 1.8s reaction beat freezes the completion timer. A graphical playtest probe also verified duplicate `JOY_BUTTON_X` handover, pausing/resuming over `EncounterComplete` (preserving cursor visibility and button focus), `KEY_DOWN` navigation without moving the swimmer, **Keep swimming** post-return revisit (*“It feels much safer back on my wrist.”* with no prompt), and **Return to title → Play** full encounter reset. Measured 54 FPS on the completion card view on the Iris 540. Physical gamepad feel remains open for human playtesting.
**Deviations from the spec**: none
