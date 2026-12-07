# TASK-013: Hear the pool above and below the water

**Feature**: FEAT-004 — Pool audio
**Spec**: `sdd/specs/pool-audio.spec.md`
**Issue**: #24
**Status**: done
**Priority**: high
**Effort**: M (2–4h)
**Depends-on**: TASK-011, TASK-012
**Assigned-to**: codex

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
| `scripts/title_screen.gd`, `scripts/main.gd`, `scripts/ui/pause_menu.gd`, `scripts/ui_sounds.gd` | Modify | Route Quit through the audio drain and stop active menu cues. |
| `tools/autotest.gd` | Modify | Check surface and underwater bus state and pause behavior. |

---

## Codebase Contract

> Use these references exactly. If you need something that is missing, check the code and update this contract first.

### Exists

Verified against `1e60102` after TASK-011 and TASK-012.

- `scenes/main.tscn:15` and `scenes/title_screen.tscn:12` instantiate `PoolEnvironment`. It is defined in `scenes/pool_environment.tscn`. The gameplay camera is at `Main/CameraRig/Camera3D` and the title camera at `TitleScreen/TitleCamera`.
- `scripts/water.gd:5` defines `Water.LEVEL`. `scripts/main.gd:57` computes fog from the camera position relative to that level. `scripts/title_screen.gd:28` keeps its camera above water.
- `scripts/ui/pause_menu.gd:49` defines `_quit_to_title() -> void`. It unpauses the tree and changes scenes. `tools/autotest.gd:31` includes the at-bracelet and resurfacing stages.

- At baseline, `scripts/title_screen.gd:18` and `scripts/ui/pause_menu.gd:11` connect their Quit buttons directly to SceneTree.quit. `scripts/main.gd:50` already connects a PauseMenu signal. `scripts/ui_sounds.gd:15` creates the Focus, Accept, and Slider players.

### Does not exist

PoolAmbience, its players, and the loops are new. The Ambience and World buses and effect index 0 are defined in `default_bus_layout.tres`. The UI bus already sends directly to Master.

---

## Implementation notes

Use Freesound sources 260263 and 209302 from the approved spec. Use the high-quality public previews of the approved recordings for these edits. The original WAVs remain behind Freesound sign-in. Use the active camera position to match visual submersion and reset the shared low-pass when leaving gameplay. Confirm a smooth blend and the specified pause attenuation. Keep only the edited game assets and their import files. Stop each stream before its tree exit, and drain active audio before application quit to handle [Godot's asynchronous playback teardown](https://github.com/godotengine/godot/issues/76745).

---

## Acceptance criteria

- [x] The title and pool surface play a clean loop. During a dive the bed crossfades and the World filter engages and clears on resurfacing.
- [x] Pause ducks the bed. Leaving an underwater pause returns to a clear title, and a fresh swim gets the correct ambience.
- [x] The replay checks the surface, the at-bracelet step, pause, and resurfacing. Exercise the underwater quit-to-title path with a rendered probe if needed.
- [x] Imports headless, launches on Ubuntu, and passes the rendered replay from source and from the Linux export.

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

**Completed by**: codex
**Date**: 2026-12-07

**Playtest results**

- Godot 4.7.2 passed a clean-cache import and launched on Ubuntu. Verified the XWayland windows using Forward+ on the Intel Iris 540.
- The surface and underwater streams are ten-second stereo PCM loops. Both wrapped without stopping in the running game. Waveform jumps at the wrap were within the normal sample-to-sample range.
- A rendered probe passed 51 checks and captured 6.5 seconds of game audio. Both streams contributed during the fade. The camera activated and cleared the World filter. Pause attenuated the audible bed by 8 dB while the stream advanced. Ambience at 0% produced silence at Master. Leaving an underwater pause restored the title's open mix and a new swim.
- Verified quitting from the title, from the pause menu, and through the window-close signal. All three released audio cleanly. The script stops active players before tree exit and gives Godot's mixer time to finish cleanup when quitting.
- Source and packaged Linux x86_64 replays completed at 60 FPS at 960×540. Inspected the ten captures from each replay. The audio assertions covered surface, at the bracelet, underwater pause, and resurfacing.
- At 1280×720 with default shadows, the matched 120-frame samples for title, surface, and underwater were 32.7/59.7/58.2 FPS on the baseline and 59.9/60.2/60.0 FPS on the updated branch. Shorter samples varied, including 53.2 FPS at the title in one run and 45.8 FPS underwater in another. The matched repeat disabled mouse steering during the measurement.
- A listening check on the player's intended speakers remains open.

**Deviations from the spec**: The shipped edits were made from the approved recordings' high-quality public previews. The original WAVs require sign-in. Credits identify both recordings and the portions used.
