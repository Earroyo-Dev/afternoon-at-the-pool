# TASK-012: Hear feedback when using menus

**Feature**: FEAT-004 — Pool audio
**Spec**: `sdd/specs/pool-audio.spec.md`
**Issue**: #23
**Status**: done
**Priority**: medium
**Effort**: M (2–4h)
**Depends-on**: TASK-011
**Assigned-to**: codex

---

## Context

Changing focus, confirming a choice, and adjusting a slider provide short cues, including when the pool is paused.

---

## Scope

- Use the approved Kenney Interface Sounds 1.0 samples for focus, confirm, and slider changes.
- Add a pause-safe UI player. Limit it to the title, settings, pause, and encounter-complete menus.

**Out of scope:** Pool ambience, swimmer effects, and bracelet cues are handled by later tasks.

---

## Files

| File | Action | Description |
| --- | --- | --- |
| `project.godot` | Modify | Register UiSounds after GameSettings. |
| `scripts/ui_sounds.gd` | Create | Connect menu signals and play the three cues on UI. |
| `assets/audio/ui_*.wav` | Create | Game-ready samples and committed import metadata. |
| Title, pause, settings, and encounter-complete scenes | Modify | Mark the visible menu scopes for audio. |
| `CREDITS.md` | Create | Record the three selected Kenney source files and license. |

---

## Codebase Contract

> Use these references exactly. If you need something that is missing, check the code and update this contract first.

### Exists

Verified against `b5f85f5` after TASK-011.

- `project.godot:22` is the autoload section. `scripts/game_settings.gd:47` uses `get_tree().node_added` to observe new nodes.
- Visible menu scopes are `TitleScreen/Menu/Card` in `scenes/title_screen.tscn:20`, `SettingsMenu` in `scenes/ui/settings_menu.tscn:6`, `PauseMenu/Overlay` in `scenes/ui/pause_menu.tscn:13`, and `EncounterComplete` in `scenes/ui/encounter_complete.tscn:6`.
- `scripts/title_screen.gd:20` and `scripts/ui/settings_menu.gd:32` set initial focus. `scripts/ui/pause_menu.gd:25` pauses the tree and focuses Resume. `scripts/ui/encounter_complete.gd:13` exposes `open() -> void`.

### Does not exist

The UiSounds autoload, credits file, and three UI assets are additions. The UI bus already routes to Master in `default_bus_layout.tres` from TASK-011. The World bus holds the disabled low-pass filter.

---

## Implementation notes

Use select_008.ogg, confirmation_003.ogg, and tick_002.ogg from the approved pack. Keep navigation and accept distinct. Rate-limit slider ticks to one per 60 ms and check that focus, mouse hover, and programmatic refresh do not double-trigger cues. Keep the player processing while paused.

---

## Acceptance criteria

- [x] Focus, confirm or toggle, and user-driven slider changes have distinct, quiet feedback in all four menus.
- [x] Pause-menu and Settings feedback works while the tree is paused. UI remains clear underwater and follows Master mute.
- [x] The three game files have file-level CC0 records in CREDITS.md and ship in the Linux export.
- [x] Imports headless, launches on Ubuntu, and passes the rendered replay from source and from the Linux export.

---

## Playtest on Ubuntu

1. Run `godot --headless --path . --import`. Launch the normal window with `godot --path .`.
2. Use keyboard, gamepad, and mouse from the title and pause. Toggle a checkbox, hold an arrow on a slider, and finish the encounter to try the completion buttons. Check initial focus silence and no doubled click.
3. Run `godot --path . --always-on-top -- --autotest --shots=<temporary-folder>` and inspect the screenshots. Export the `Linux` preset to a temporary path, run its own rendered replay with the same arguments, and inspect its screenshots. Keep both windows visible on Wayland. Record Iris 540 FPS and any listening or hardware checks that still need a human.

---

## Instructions for the implementer

1. Read the whole spec.
2. Check that every task in `Depends-on` is in `sdd/tasks/completed/`.
3. Check the Codebase Contract against the code; update it before coding if something changed.
4. Set `Status: in-progress` and `Assigned-to`.
5. Create the branch `feat/TASK-<NNN>-<slug>` from `main`.
6. Implement only the scope. Record extra work as a new task.
7. Check the acceptance criteria and run the playtest.
8. Move this file to `sdd/tasks/completed/` and fill in the completion note.
9. Open a pull request to `main` with `Closes #<N>` and wait for the owner's merge approval. Keep the branch on both the local checkout and the remote.

---

## Completion note

**Completed by**: codex
**Date**: 2026-12-07

**Playtest results**

- Verified 37 checks in the rendered Ubuntu build at 960×540. Captured distinct UI audio when moving focus, confirming a choice, toggling a checkbox, and moving a slider. Initial and restored focus remained quiet. Clicking a control after hovering did not replay its focus cue. Slider changes were limited to one cue per 60 ms.
- Tested title, Settings, pause, and encounter completion with keyboard, mouse, and simulated gamepad input. The UI cue kept the same captured peak while paused underwater with the World low-pass enabled for the probe. Master mute applied to the common output.
- Godot 4.7.2 imported successfully from an empty cache and launched normally. Verified the three CC0 cues in the Linux package. The source and exported x86_64 replays completed the bracelet encounter at 60 FPS. Inspected all ten frames from each run.
- On the Iris 540 at 1280×720 with shadows enabled, the back-to-back comparison measured 59.0 to 59.8 FPS in title Settings and 59.9 to 59.7 FPS in pause Settings, baseline to updated branch. An earlier unmatched sample measured 41.6 and 58.1 FPS.
- A physical controller check and listening on the player's intended speakers remain open.

**Deviations from the spec**: None.
