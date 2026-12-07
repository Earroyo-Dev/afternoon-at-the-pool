# TASK-015: Hear the glint, pickup, return, and completion

**Feature**: FEAT-004 — Pool audio
**Spec**: `sdd/specs/pool-audio.spec.md`
**Issue**: #26
**Status**: pending
**Priority**: high
**Effort**: M (2–4h)
**Depends-on**: TASK-014
**Assigned-to**: unassigned

---

## Context

Audio helps locate the lost bracelet and marks each step when it is collected and returned.

---

## Scope

- Generate four original cues. Add the positional loop and the three encounter one-shots.
- Complete the encounter audio replay assertions, Linux-export checks, and player-facing audio and license documentation.

**Out of scope:** Music, voices, and additional external samples.

---

## Files

| File | Action | Description |
| --- | --- | --- |
| `tools/generate_sounds.py` | Create | Generate the four original sound effects deterministically. |
| `assets/audio/*.wav` | Create | Original glint, pickup, handover, and completion cues and imports. |
| `scripts/bracelet.gd and scenes/bracelet.tscn` | Modify | Play the glint loop until collection. |
| `scripts/main.gd and scenes/main.tscn` | Modify | Play the three encounter cues at their existing transitions. |
| `tools/autotest.gd` | Modify | Assert playback milestones and duplicate-press and pause behavior. |
| `README.md and LICENSE-ASSETS.md` | Modify | Document controls, original audio rights, and the CC0 credit records. |

---

## Codebase Contract

> Use these references exactly. If you need something that is missing, check the code and update this contract first.

### Exists

Verified against the gameplay tree at `f846fc2`.

- `scenes/bracelet.tscn:56` defines the bracelet root. `Glint` and `GlintLight` are its children. `scripts/bracelet.gd:25` defines `is_collected() -> bool` and line 30 defines idempotent `collect() -> void`.
- `scripts/main.gd:15` sets the 1.8-second reaction beat. Lines 88, 97, and 109 define `_pick_up_bracelet() -> void`, `_return_bracelet() -> void`, and `_open_encounter_complete() -> void`. Line 57 runs the pause-sensitive timer.
- `tools/autotest.gd:31` covers duplicate presses and the pause during the post-return reaction. `export_presets.cfg:3` names the Linux preset and line 9 exports all resources.
- `README.md:80` records rights and credits. `LICENSE-ASSETS.md` establishes MIT for scripts and tools and reserved rights for original creative assets.

### Does not exist

The generator, original audio streams, GlintAudio, and EncounterAudio are additions. The Effects bus is provided by TASK-011.

---

## Implementation notes

Use a single dry sound palette with distinct timings for each cue. Keep the positional twinkle quiet. Observe the established game transitions so repeated Interact input cannot replay the same cue. Keep third-party license notices in CREDITS.md and document the original sounds as reserved.

---

## Acceptance criteria

- [ ] The glint grows louder nearby, falls silent on pickup, and plays again on a fresh swim.
- [ ] Pickup, return, and completion each play one distinct sound. Pause during the reaction delays the final cue until the card opens.
- [ ] The four original cues regenerate byte for byte. Documentation describes all volume controls and the licensing split.
- [ ] The source and exported replay assert all cue states and complete the bracelet encounter.
- [ ] Imports headless, launches on Ubuntu, and passes the rendered replay from source and from the Linux export.

---

## Playtest on Ubuntu

1. Run `godot --headless --path . --import`. Launch the normal window with `godot --path .`.
2. Follow the glint, pick up the bracelet, return it, pause during the reaction, and wait for the completion card. Repeat on the exported build. Compare levels, cue identity, and FPS with the previous tasks.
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
