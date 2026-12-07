# TASK-012: Hear feedback when using menus

**Feature**: FEAT-004 — Pool audio
**Spec**: `sdd/specs/pool-audio.spec.md`
**Issue**: #23
**Status**: pending
**Priority**: medium
**Effort**: M (2–4h)
**Depends-on**: TASK-011
**Assigned-to**: unassigned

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
| `CREDITS.md` | Create | Record the three selected Kenney source files and license. |

---

## Codebase Contract

> Use these references exactly. If you need something that is missing, check the code and update this contract first.

### Exists

Verified against the gameplay tree at `f846fc2`.

- `project.godot:22` is the autoload section. `scripts/game_settings.gd:33` uses `get_tree().node_added` to observe new nodes.
- Menu roots are `TitleScreen/Menu` in `scenes/title_screen.tscn:18`, `SettingsMenu` in `scenes/ui/settings_menu.tscn:6`, `PauseMenu` in `scenes/ui/pause_menu.tscn:7`, and `EncounterComplete` in `scenes/ui/encounter_complete.tscn:6`.
- `scripts/title_screen.gd:20` and `scripts/ui/settings_menu.gd:29` set initial focus. `scripts/ui/pause_menu.gd:25` pauses the tree and focuses Resume. `scripts/ui/encounter_complete.gd:13` exposes `open() -> void`.

### Does not exist

The UiSounds autoload, credits file, and three UI assets are additions. The UI bus comes from TASK-011.

---

## Implementation notes

Use select_008.ogg, confirmation_003.ogg, and tick_002.ogg from the approved pack. Keep navigation and accept distinct. Rate-limit slider ticks to one per 60 ms and check that focus, mouse hover, and programmatic refresh do not double-trigger cues. Keep the player processing while paused.

---

## Acceptance criteria

- [ ] Focus, confirm or toggle, and user-driven slider changes have distinct, quiet feedback in all four menus.
- [ ] Pause-menu and Settings feedback works while the tree is paused. UI remains clear underwater and follows Master mute.
- [ ] The three game files have file-level CC0 records in CREDITS.md and ship in the Linux export.
- [ ] Imports headless, launches on Ubuntu, and passes the rendered replay from source and from the Linux export.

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

*(Fill in when finished.)*

**Completed by**:
**Date**: YYYY-MM-DD
**Commits**:
**Playtest results**: what was tried and what was observed
**Deviations from the spec**: none | <describe>
