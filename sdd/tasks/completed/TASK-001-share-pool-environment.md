# TASK-001: Share the pool environment without changing the swim

**Feature**: FEAT-001 — Game shell
**Spec**: `sdd/specs/game-shell.spec.md`
**Issue**: #2
**Status**: done
**Priority**: high
**Effort**: M (2–4h)
**Depends-on**: none
**Assigned-to**: codex

---

## Context

Module 0 gives the title and the encounter a single pool to render. The existing encounter is the visual and collision baseline.

---

## Scope

Move the static environment, its resources and collisions into a reusable scene. Instance it at the same transform in gameplay, update the fog reference and put the sun in the `shadow_casters` group.

**Out of scope:** Title art, camera behavior, menu controls and lighting changes.

---

## Files

| File | Action | Description |
| --- | --- | --- |
| `scenes/pool_environment.tscn` | Create | Shared world scene. |
| `scenes/main.tscn` | Modify | Replace the static world nodes with one instance. |
| `scripts/main.gd` | Modify | Resolve the environment through the instance. |

---

## Codebase Contract

### Exists

Verified on `main` at `1ec528c` against the current working tree. `scenes/main.tscn` contains root children `WorldEnvironment`, `Sun`, `Pool`, `Lawn`, and `Water`. `Pool` contains `Deck`, `Basin`, `BoardStand`, and `DivingBoard`; `Lawn` contains `Ground` and `DeckOpening`. `Sun.shadow_enabled` is true. `scripts/main.gd:35` reads `$WorldEnvironment.environment`. `tools/autotest.gd` resolves `Swimmer`, `CameraRig`, and `Bracelet` as children of `Main`.

### Does not exist at baseline

`pool_environment.tscn` and the `shadow_casters` group are new.

---

## Implementation notes

The working copy of `scenes/main.tscn` includes pre-existing scene edits. Preserve them and capture the actual pre-extraction scene before moving nodes. Keep `Bracelet`, `Swimmer`, `CameraRig` and `HUD` at their existing paths. Keep collisions, shader parameters, geometry, lighting and water height intact.

---

## Acceptance criteria

- [x] The surface, underwater view, diving board and bracelet look the same at the corresponding encounter steps.
- [x] The player can swim, collide with the pool, dive, recognize the bracelet and resurface as before.
- [x] Gameplay fog follows the camera using `$PoolEnvironment/WorldEnvironment`; the shared sun belongs to `shadow_casters`.
- [x] `godot --headless --path . --import` finishes without scene or script errors.
- [x] The Ubuntu playtest passes; record any unavailable hardware checks.

---

## Playtest on Ubuntu

1. Run the autotest before editing and again after extraction in separate temporary folders. Compare all seven corresponding images, allowing for animated water and glint. Check the recognition result. Then swim to the board, dive to the floor and resurface in the interactive game.
2. Launch the normal game with `godot --path .`. Run `godot --path . --always-on-top -- --autotest --shots=<temporary-folder>` and inspect the captured frames. Keep the window visible on Wayland. Record FPS for any new scene.

---

## Instructions for the implementer

1. Read the whole spec.
2. Check that every task in `Depends-on` is in `sdd/tasks/completed/`.
3. Check the Codebase Contract against the code; update it before coding if something changed.
4. Set `Status: in-progress` and `Assigned-to`.
5. Create the branch `feat/TASK-001-share-pool-environment` from `main`.
6. Implement only the scope. Record extra work as a new task.
7. Check the acceptance criteria and run the playtest.
8. Move this file to `sdd/tasks/completed/` and fill in the completion note.
9. Open a pull request to `main` with `Closes #N` using the linked issue number. Wait for owner approval before merging.

---

## Completion note

**Completed by**: codex

**Date**: 2026-12-06

**Commits**: See this task branch and its pull request, based on `0d2529b`.

**Playtest results**: Godot 4.7.2 imported and launched on Ubuntu. Compared seven before/after frames: waterline, tiles, board, swimmer, glint and discovery HUD match. The encounter reported recognition at 49 FPS; a second windowed input test swam, dived and resurfaced. One earlier replay deviated from its route; repeating it reproduced the baseline.
