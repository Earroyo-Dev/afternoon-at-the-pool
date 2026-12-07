# TASK-013: Hear the pool above and below the water

**Feature**: FEAT-004 — Pool audio
**Spec**: `sdd/specs/pool-audio.spec.md`
**Issue**: #24
**Status**: pending
**Priority**: high
**Effort**: M (2–4h)
**Depends-on**: TASK-011, TASK-012
**Assigned-to**: unassigned

---

## Context

The pool has a calm outdoor bed that becomes muffled beneath the surface, while menus remain audible.

---

## Scope

- Prepare the approved surface and underwater recordings as seamless loops.
- Add shared pool ambience, a camera-driven crossfade, World low-pass control, and pause attenuation.

**Out of scope:** Movement sounds and encounter chimes have their own tasks.

---

## Files

| File | Action | Description |
| --- | --- | --- |
| `scenes/pool_environment.tscn` | Modify | Add PoolAmbience and its two players. |
| `scripts/audio/pool_ambience.gd` | Create | Crossfade, filter lifecycle, and pause attenuation. |
| `assets/audio/ambience_*.wav` | Create | Two edited loops and forward-loop imports. |
| `CREDITS.md` | Modify | Add source and edit notes for both recordings. |
| `tools/autotest.gd` | Modify | Check surface and underwater bus state and pause behavior. |

---

## Codebase Contract

> Use these references exactly. If you need something that is missing, check the code and update this contract first.

### Exists

Verified against the gameplay tree at `f846fc2`.

- `scenes/main.tscn:15` and `scenes/title_screen.tscn:12` instantiate `PoolEnvironment`. It is defined in `scenes/pool_environment.tscn`. The gameplay camera is at `Main/CameraRig/Camera3D` and the title camera at `TitleScreen/TitleCamera`.
- `scripts/water.gd:5` defines `Water.LEVEL`. `scripts/main.gd:57` computes fog from the camera position relative to that level. `scripts/title_screen.gd:28` keeps its camera above water.
- `scripts/ui/pause_menu.gd:49` defines `_quit_to_title() -> void`. It unpauses the tree and changes scenes. `tools/autotest.gd:31` includes the at-bracelet and resurfacing stages.

### Does not exist

PoolAmbience, its two new players, and its loop assets do not exist. TASK-011 supplies the Ambience and World buses.

---

## Implementation notes

Use Freesound sources 260263 and 209302 from the approved spec. The original WAVs require sign-in. Use the active camera position to match visual submersion and reset the shared low-pass when leaving gameplay. Confirm a smooth blend and the specified pause attenuation. Only add edited game assets and their import files.

---

## Acceptance criteria

- [ ] The title and pool surface play a clean loop. During a dive the bed crossfades and the World filter engages and clears on resurfacing.
- [ ] Pause ducks the bed. Leaving an underwater pause returns to a clear title, and a fresh swim gets the correct ambience.
- [ ] The replay checks the surface, the at-bracelet step, pause, and resurfacing. Exercise the underwater quit-to-title path with a rendered probe if needed.
- [ ] Imports headless, launches on Ubuntu, and passes the rendered replay from source and from the Linux export.

---

## Playtest on Ubuntu

1. Run `godot --headless --path . --import`. Launch the normal window with `godot --path .`.
2. Listen at the title, on the surface, and below the waterline. Pause underwater, resume, then use Quit to title during an underwater pause. Check both loops at their joins and record title, surface, and underwater FPS on the Iris 540.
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
