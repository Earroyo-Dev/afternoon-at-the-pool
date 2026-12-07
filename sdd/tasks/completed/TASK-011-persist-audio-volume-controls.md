# TASK-011: Adjust and save the three volume levels

**Feature**: FEAT-004 — Pool audio
**Spec**: `sdd/specs/pool-audio.spec.md`
**Issue**: #22
**Status**: done
**Priority**: high
**Effort**: M (2–4h)
**Depends-on**: none
**Assigned-to**: codex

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
- `scripts/ui/settings_menu.gd:29` opens the menu and sets focus. Line 46 refreshes controls with no-signal setters. At baseline, `tools/autotest.gd:15` takes a reference to `CameraRig`, and line 31 starts the replay. `scripts/camera_rig.gd:51` handles mouse motion in `_unhandled_input(event: InputEvent) -> void`.

### Does not exist

The default layout resource, the three audio settings keys, and the new sliders are additions in this task.

---

## Implementation notes

Keep UI routed directly to Master. Route Ambience and Effects through World. Use separate bounds for volume validation. Test with isolated settings data so the player's saved file stays intact. Keep Back reachable at 1280×720 and a smaller window. During the replay, disable the camera rig's desktop mouse handler so the test follows the same path when the physical mouse moves.

---

## Acceptance criteria

- [x] All three controls appear from both menus, apply to their buses as values change, and are reachable with mouse, keyboard, and gamepad.
- [x] At 0% each bus is muted. Raising its slider restores the updated gain. Existing preferences from v0.1.0 survive and missing volume keys default to 80%.
- [x] The replay verifies routing, gains, and zero mute.
- [x] Imports headless, launches on Ubuntu, and passes the rendered replay from source and from the Linux export.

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

**Completed by**: codex
**Date**: 2026-12-07

**Playtest results**

- Godot 4.7.2 imported the project headless and launched on the Ubuntu GNOME desktop through XWayland using Forward+ on the Intel Iris 540.
- Tested title and pause Settings with keyboard, mouse, and simulated gamepad input at 960×540 and 1280×720. All controls and Back were visible. Checked immediate gain changes, explicit mute at zero on all three buses, and unmute. A restarted process restored Master at 0%, Ambience at 5%, and Effects at 100%.
- Loading a v0.1.0 settings file preserved the existing settings and used 80% for each missing volume. Invalid volume settings fell back to defaults in an isolated profile.
- The source replay and standalone Ubuntu x86_64 export both completed the full bracelet encounter at 60 FPS at 960×540. Inspected ten frames from each, including underwater pause, pickup, handover, and completion. Source used legacy defaults. Export verified Master mute, Ambience at 35%, and Effects at 60%.
- In separate 90-frame samples at 1280×720, the title Settings averaged 59.8 FPS and the pause Settings averaged 59.6 FPS with default shadows.

**Deviations from the spec**: The replay ignores desktop mouse motion after an early export run was steered off course. Normal camera input and the scripted replay actions keep their usual paths. The task adds bus controls without production sound assets. The later audio tasks cover listening checks, and a physical controller playtest remains pending.
