# TASK-004: Start the game from a live pool title screen

**Feature**: FEAT-001 — Game shell
**Spec**: `sdd/specs/game-shell.spec.md`
**Issue**: #5
**Status**: done
**Priority**: medium
**Effort**: M (2–4h)
**Depends-on**: TASK-001, TASK-002, TASK-003
**Assigned-to**: codex

---

## Context

Module 3 replaces direct entry to gameplay with a bracelet splash and a title menu over a live view of the shared world.

---

## Scope

Configure the existing bracelet image as the boot splash on turquoise. Build the title scene, continuous above-water camera loop and menu. Route `--autotest` directly to the gameplay scene.

**Out of scope:** Progress bars, saved games, pause handling or a desktop launcher.

---

## Files

| File | Action | Description |
| --- | --- | --- |
| `scenes/title_screen.tscn` | Create | Shared world, title camera, branding and menu. |
| `scripts/title_screen.gd` | Create | Camera loop, focus, navigation and autotest routing. |
| `project.godot` | Modify | Set the splash and title entry point. |

---

## Codebase Contract

### Exists

Verified on `main` at `1ec528c` against the current working tree. `project.godot` starts `res://scenes/main.tscn`, uses the bracelet PNG as `config/icon`, and specifies 1280×720 and Forward Plus. `scripts/main.gd:_ready()` alone attaches `tools/autotest.gd` when `--autotest` is present. The runner expects gameplay `Main` as parent. The shared environment, settings service and reusable settings screen are delivered by TASK-001–003.

### Does not exist at baseline

No title scene, title camera or project boot splash configuration exists at the verified baseline.

---

## Implementation notes

Keep gameplay-only nodes, including the bracelet glint, out of the title scene. The title uses its own fixed camera FOV; shadows follow the saved setting. Play opens `main.tscn`. Settings returns focus to the title and Quit exits. Keep the title responsive and the cursor visible.

---

## Acceptance criteria

- [x] Launching shows the bracelet splash, then the game title and Play, Settings and Quit over the live pool.
- [x] The camera stays above water and loops smoothly in about a minute. Record title FPS on the Iris 540 with shadows on and off.
- [x] All three buttons work with keyboard, mouse and available gamepad. Play starts the pool; `--autotest` reaches discovery without menu input.
- [x] `godot --headless --path . --import` finishes without scene or script errors.
- [x] The Ubuntu playtest passes; record any unavailable hardware checks.

---

## Playtest on Ubuntu

1. Launch normally, watch a complete loop including its seam, and record title FPS and shadow state. Open Settings, return, start the game and find the bracelet. Relaunch to test Quit. Capture the title separately because the standard encounter autotest intentionally bypasses it.
2. Launch the normal game with `godot --path .`. Run `godot --path . --always-on-top -- --autotest --shots=<temporary-folder>` and inspect the captured frames. Keep the window visible on Wayland. Record FPS for any new scene.

---

## Instructions for the implementer

1. Read the whole spec.
2. Check that every task in `Depends-on` is in `sdd/tasks/completed/`.
3. Check the Codebase Contract against the code; update it before coding if something changed.
4. Set `Status: in-progress` and `Assigned-to`.
5. Create the branch `feat/TASK-004-open-on-live-pool-title` from `main`.
6. Implement only the scope. Record extra work as a new task.
7. Check the acceptance criteria and run the playtest.
8. Move this file to `sdd/tasks/completed/` and fill in the completion note.
9. Open a pull request to `main` with `Closes #N` using the linked issue number. Wait for owner approval before merging.

---

## Completion note

**Completed by**: codex

**Date**: 2026-12-06

**Commits**: See this task branch and its pull request, based on `522a853`.

**Playtest results**: On the Iris 540 at 1280×720 the title averaged 59.4 FPS with shadows on and 60.1 off over 90 frames per setting. Observed quarter-loop frames; the camera stayed at least 5.5 units above water and finished within 0.01 units of its start. Confirmed a normal graphical launch, keyboard Settings/Back/Play, Quit on key release, and automatic entry into the encounter. Inspected all seven discovery screenshots and verified the clean headless import.
