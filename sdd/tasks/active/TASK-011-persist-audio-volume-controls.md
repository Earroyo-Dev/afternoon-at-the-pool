# TASK-011: Adjust and save the three volume levels

**Feature**: FEAT-004 — Pool audio
**Spec**: `sdd/specs/pool-audio.spec.md`
**Issue**: #22
**Status**: pending
**Priority**: high
**Effort**: M (2–4h)
**Depends-on**: none
**Assigned-to**: unassigned

---

## Context

The player can independently adjust overall loudness, background ambience, and gameplay effects from the shared Settings screen.

---

## Scope

- Create the five-bus layout from the spec, with the World low-pass effect disabled at startup.
- Add all three sliders, zero-volume bus muting, persistent settings, and v0.1.0 compatibility.

**Out of scope:** Sound files and feedback players belong to later tasks.

---

## Files

| File | Action | Description |
| --- | --- | --- |
| `default_bus_layout.tres` | Create | Master, UI, World, Ambience, and Effects routing. |
| `scripts/game_settings.gd` | Modify | Persist and apply the three gains and mute states. |
| `scenes/ui/settings_menu.tscn` | Modify | Three volume controls and percentage readouts. |
| `scripts/ui/settings_menu.gd` | Modify | Connect each control to GameSettings. |
| `tools/autotest.gd` | Modify | Check bus routing, gain, and zero mute. |

---

## Codebase Contract

> Use these references exactly. If you need something that is missing, check the code and update this contract first.

### Exists

Verified against the gameplay tree at `f846fc2`.

- `project.godot:22` registers `GameSettings`. The project uses Godot's default bus-layout path.
- `scripts/game_settings.gd:4` exposes `changed`. Lines 39, 47, 63, and 71 define `load_settings() -> void`, `set_preference(key: String, value: Variant) -> void`, `save_settings() -> void`, and `_validated(key: String, value: Variant) -> Variant`. The `settings` section in `user://settings.cfg` uses keys from `DEFAULTS`.
- `scenes/ui/settings_menu.tscn:38` has `Center/Panel/Options`. The existing controls include `%FieldOfView`, `%InvertLook`, and `%BackButton`. Title and pause both instantiate this scene.
- `scripts/ui/settings_menu.gd:29` opens the menu and sets focus. Line 46 refreshes controls with no-signal setters. `tools/autotest.gd:31` starts the encounter replay.

### Does not exist

The default layout resource, the three audio settings keys, and the new sliders are additions in this task.

---

## Implementation notes

Keep UI routed directly to Master. Route Ambience and Effects through World. Use separate bounds for volume validation. Test with isolated settings data so the player's saved file stays intact. Keep Back reachable at 1280×720 and a smaller window.

---

## Acceptance criteria

- [ ] All three controls appear from both menus, apply to their buses as values change, and are reachable with mouse, keyboard, and gamepad.
- [ ] At 0% each bus is muted. Raising its slider restores the updated gain. Existing preferences from v0.1.0 survive and missing volume keys default to 80%.
- [ ] The replay verifies routing, gains, and zero mute.
- [ ] Imports headless, launches on Ubuntu, and passes the rendered replay from source and from the Linux export.

---

## Playtest on Ubuntu

1. Run `godot --headless --path . --import`. Launch the normal window with `godot --path .`.
2. Open Settings from the title and pause. Use the full slider range, go back, and relaunch. Use an isolated v0.1.0 settings file to verify defaults and existing values.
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
