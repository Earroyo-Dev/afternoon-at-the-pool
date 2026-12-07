# TASK-005: Pause and resume the swim

**Feature**: FEAT-001 — Game shell
**Spec**: `sdd/specs/game-shell.spec.md`
**Issue**: #6
**Status**: done
**Priority**: medium
**Effort**: M (2–4h)
**Depends-on**: TASK-002, TASK-003
**Assigned-to**: codex

---

## Context

Module 4 lets players suspend the encounter, edit preferences, resume at the same point or leave the pool.

---

## Scope

Add the pause overlay above the HUD, replace Esc-to-release behavior, update control hints, and extend the encounter autotest to pause, capture, resume and finish.

**Out of scope:** Saving progress, resetting the swimmer, and implementing the title scene (TASK-004).

---

## Files

| File | Action | Description |
| --- | --- | --- |
| `scenes/ui/pause_menu.tscn` | Create | Overlay and shared settings scene. |
| `scripts/ui/pause_menu.gd` | Create | Pause state, focus, cursor and exit paths. |
| `scenes/main.tscn` | Modify | Add menu and update HUD control hints. |
| `scripts/main.gd` | Modify | Replace conflicting Esc/click behavior. |
| `tools/autotest.gd` | Modify | Exercise the real pause input and capture it before resuming. |
| `README.md` | Modify | Update the controls table for Esc and Start. |

---

## Codebase Contract

### Exists

Verified on `main` at `1ec528c` against the current working tree. `scripts/main.gd:_unhandled_input()` frees the mouse on `ui_cancel` and captures it on click. `Main/HUD/ControlsLabel` and the README currently describe Esc as releasing the mouse. The autotest is a gameplay child and `_shot()` awaits `RenderingServer.frame_post_draw`. `shaders/glint.gdshader` uses `TIME`. TASK-002 supplies `pause`; TASK-003 supplies Settings and its `closed` signal.

Godot 4.7.2 on this Ubuntu machine exposed keyboard-only bindings for `ui_accept` and `ui_cancel`. The existing autoload `scripts/input_actions.gd` will supply missing gamepad bindings for these built-in actions.

The Environment subresource in `scenes/pool_environment.tscn` was shared. Gameplay changes its fog; exiting an underwater dive reproduced fog on the title. Make that resource local to each scene instance.

### Does not exist at baseline

No pause overlay or pause test step exists at baseline. TASK-004 owns `res://scenes/title_screen.tscn`; verify that integration once both branches are available.

---

## Implementation notes

Keep the menu processing while paused, focus Resume on open, show the cursor and consume overlapping `pause`/`ui_cancel` events once. Settings Back returns to pause. Unpause before switching to title. Resume recaptures the mouse. Ensure the paused autotest can deliver the closing input and record whether the glint keeps animating.

---

## Acceptance criteria

- [x] Esc or Start freezes gameplay and opens Resume, Settings, Quit to title and Quit game. Resuming preserves the swimmer’s position while diving.
- [x] While paused, settings and menu navigation work; Esc in Settings goes back one level. The game stays paused on window focus loss and regain (tested through focus notifications).
- [x] Quit to title opens a responsive title and Quit game exits. Controls agree in-game and in the README; the autotest captures pause and completes discovery.
- [x] `godot --headless --path . --import` finishes without scene or script errors.
- [x] The Ubuntu playtest passes; record any unavailable hardware checks.

---

## Playtest on Ubuntu

1. Launch the pool, dive, pause, Alt-Tab and return. Change a setting, press Back, resume and check position and mouse capture. Repeat using Start if a gamepad is available. Test both exit paths and inspect the pause screenshot. Develop alongside TASK-004 if desired; verify Quit to title with its scene present before declaring integration complete.
2. Launch the normal game with `godot --path .`. Run `godot --path . --always-on-top -- --autotest --shots=<temporary-folder>` and inspect the captured frames. Keep the window visible on Wayland. Record FPS for any new scene.

---

## Instructions for the implementer

1. Read the whole spec.
2. Check that every task in `Depends-on` is in `sdd/tasks/completed/`.
3. Check the Codebase Contract against the code; update it before coding if something changed.
4. Set `Status: in-progress` and `Assigned-to`.
5. Create the branch `feat/TASK-005-pause-and-resume-the-swim` from `main`.
6. Implement only the scope. Record extra work as a new task.
7. Check the acceptance criteria and run the playtest.
8. Move this file to `sdd/tasks/completed/` and fill in the completion note.
9. Open a pull request to `main` with `Closes #N` using the linked issue number. Wait for owner approval before merging.

---

## Completion note

**Completed by**: codex

**Date**: 2026-12-06

**Commits**: See this task branch and its pull request, based on `9cd2ab3`.

**Playtest results**: Godot 4.7.2 imported and launched on Ubuntu. Eight rendered screenshots show discovery, the paused diver at the same coordinates, and the return to the surface. Esc and simulated gamepad Start/A navigated pause, Settings, both exits, and a new swim. Focus loss and regain notifications kept the encounter paused. Leaving underwater returned to a clear title. Pause measured 59 FPS on the Iris 540. A separate rendered probe confirmed the shader glint continues twinkling while its light and gameplay freeze. Physical controller and manual Alt-Tab testing remain open.
