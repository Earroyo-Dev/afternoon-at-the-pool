# TASK-014: Hear strokes, splashes, and bubbles while swimming

**Feature**: FEAT-004 — Pool audio
**Spec**: `sdd/specs/pool-audio.spec.md`
**Issue**: #25
**Status**: done
**Priority**: medium
**Effort**: M (2–4h)
**Depends-on**: TASK-013
**Assigned-to**: codex, antigravity

---

## Context

Swimming, diving, and resurfacing each sound distinct. Underwater movement produces occasional bubbles.

---

## Scope

- Edit the approved stroke, dive, and bubble recordings into four positional cues.
- Use swimmer state and velocity to trigger short strokes, an entry splash, a surfacing splash, and occasional bubbles.

**Out of scope:** Swimmer physics and controls, the ambient loops, and bracelet cues.

---

## Files

| File | Action | Description |
| --- | --- | --- |
| `scenes/swimmer.tscn` | Modify | Add SwimmerAudio and players routed through Effects. |
| `scripts/audio/swimmer_audio.gd` | Create | Observe swimmer state and time cues. |
| `assets/audio/*.wav` | Create | Stroke, dive, surface splash, and bubble edits and imports. |
| `CREDITS.md` | Modify | Add source details and credit for the four edits. |
| `scripts/main.gd`, `scripts/audio/pool_ambience.gd` | Modify | Stop swimmer cues on quit and drain the audio mixer using elapsed time. |
| `tools/autotest.gd` | Modify | Assert the swimmer cue events at existing replay steps. |

---

## Codebase Contract

> Use these references exactly. If you need something that is missing, check the code and update this contract first.

### Exists

Verified against `b73bc9d` after TASK-013.

- `scenes/swimmer.tscn:40` defines the `Swimmer` CharacterBody3D. `scripts/swimmer.gd:24` has `float_height() -> float`, line 28 has `is_at_surface() -> bool`, and line 32 has `is_underwater() -> bool`. Line 36 drives the inherited `velocity`.
- `scripts/water.gd:5` defines `Water.LEVEL`. The surface and underwater predicates have different thresholds.
- `tools/autotest.gd` runs the approach, dive, pause, and rise. `scenes/main.tscn:20` instantiates the swimmer. `scripts/main.gd:51` routes Quit through PoolAmbience, whose `quit_game(exit_code: int = 0) -> void` drains active playback before shutdown.

### Does not exist

SwimmerAudio and the four stream assets are additions. TASK-011 supplies Effects, and TASK-013 supplies underwater filtering.

---

## Implementation notes

Use Freesound sources 530158 for strokes and the surfacing edit, 434978 for dive, and 208816 for bubbles. The edits use the high-quality public previews of the approved recordings. The original WAVs remain behind Freesound sign-in. Downmix positional effects and fade the edits. Seed bubble timing, initialize water-state tracking without a startup splash, and observe the spec's per-splash cooldown.

---

## Acceptance criteria

- [x] Strokes follow surface movement and stop when the swimmer stops. Diving and resurfacing trigger their own sounds once per transition.
- [x] Underwater movement produces occasional bubbles. Bobbing at the boundary does not spam effects. Gameplay sound sources freeze on pause.
- [x] The replay verifies swimmer cue triggers and the unchanged encounter outcome.
- [x] Imports headless, launches on Ubuntu, and passes the rendered replay from source and from the Linux export.

---

## Playtest on Ubuntu

1. Run `godot --headless --path . --import`. Launch the normal window with `godot --path .`.
2. Swim, stop, dive, swim underwater, and resurface. Bob at the surface and pause with an effect playing. Try Effects at 0% and at a higher value. Record surface and underwater FPS and listening observations.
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

**Completed by**: codex, antigravity
**Date**: 2026-12-07
**Commits**: See branch `feat/TASK-014-add-swimmer-water-effects` and its pull request, based on `b73bc9d`.
**Playtest results**: Imported (`godot --headless --path . --import`), launched, and verified on Ubuntu Wayland (`Intel Iris Graphics 540`, Godot 4.7.2, 1280×720). Source and exported Linux binary replays both passed all assertions (`strokes=20 dive=1 bubbles=1 resurface=1`, `fps=60` source / `fps=59` export) with zero audio shutdown warnings after disabling `SwimmerAudio` physics processing and `PoolAmbience` processing during the 120 ms quit drain. Inspected rendered screenshots from both runs. A graphical edge-case probe confirmed silent stationary start, strokes ceasing when stopping, zero splash spam while bobbing near the waterline (`y` between `-0.1` and `-0.38`), frozen cues during pause, `Effects` bus muting at 0% and unmuting on restore, and clean mid-swim quit (`surface_fps=53`, `underwater_fps=59`). Listening over speakers/headphones remains for human playtesting.
**Deviations from the spec**: none (used the approved Freesound high-quality public previews as recorded in `CREDITS.md` because original WAV downloads require Freesound sign-in).
