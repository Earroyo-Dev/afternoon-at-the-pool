# TASK-007: Meet the bracelet owner at the pool's edge

**Feature**: FEAT-002 — Return the bracelet
**Spec**: `sdd/specs/return-the-bracelet.spec.md`
**Issue**: #13
**Status**: done
**Priority**: high
**Effort**: M (2–4h)
**Depends-on**: TASK-006
**Assigned-to**: antigravity

---

## Context

Implements Module 2 of `FEAT-002` using the accepted Option B dialogue design (`sdd/proposals/dialogue.brainstorm.md`). Adds the Inspector-editable `.tres` dialogue resource, its simple reader, and the primitive poolside girl rubbing her wrist near the diving board—visible from afar on the live title screen and ready to give her hint or ask about her fish when approached at the surface.

---

## Scope

- Create `EncounterDialogue` (`scripts/dialogue/encounter_dialogue.gd`), a typed `Resource` with Inspector-editable English fields (`speaker_name`, `hint_line`, `carrying_line`, `returned_line`, `after_return_line`), and author `resources/dialogue/bracelet_owner.tres` preserving *“It slipped off when I jumped in.”* and *“Did you find my fish?”*.
- Create `DialogueReader` (`scripts/dialogue/dialogue_reader.gd`) to validate missing lines with author-facing `push_warning` messages and select the line matching the encounter state without failing on empty text.
- Build `scenes/bracelet_owner.tscn` and `scripts/bracelet_owner.gd` using Godot primitive meshes: idle wrist-rubbing animation, a hidden `ReturnedBracelet` placeholder on her wrist for `TASK-008`, and a `TalkArea` (`collision_layer = 0`, `collision_mask = 2`) whose surface engagement requires `swimmer.is_at_surface()`.
- Instance `BraceletOwner` in `scenes/pool_environment.tscn` on the north coping beside the diving board (`Vector3(-2.4, 0.3, -12.55)`) so she appears from afar on `TitleScreen` and up close in `Main`.
- Connect `$PoolEnvironment/BraceletOwner` in `scripts/main.gd` to display `hint_line` when approached at the surface in `LOOKING` and `carrying_line` when approached at the surface in `CARRYING`, clearing her line on leaving or diving and never repeating per frame while remaining beside her.
- Extend `tools/autotest.gd` to visit the girl at the surface before diving (`02_owner_hint`), dive and pick up the bracelet, resurface beside her (`06_owner_carrying`), and assert her surface lines.

**Out of scope:**

- Handing over the bracelet with `interact`, playing her visible return reaction, and showing the encounter-complete card (belongs to `TASK-008`).

---

## Files

| File | Action | Description |
| --- | --- | --- |
| `scripts/dialogue/encounter_dialogue.gd` | CREATE | Typed `Resource` class with Inspector-editable encounter lines. |
| `scripts/dialogue/dialogue_reader.gd` | CREATE | Reader and validator for `EncounterDialogue` resources. |
| `resources/dialogue/bracelet_owner.tres` | CREATE | Saved English dialogue resource for the poolside girl. |
| `scenes/bracelet_owner.tscn` | CREATE | Primitive poolside character with `Model` and `TalkArea`. |
| `scripts/bracelet_owner.gd` | CREATE | Idle wrist-rubbing motion and surface-only `TalkArea` engagement signals. |
| `scenes/pool_environment.tscn` | MODIFY | Instance `BraceletOwner` on the north coping near the diving board. |
| `scripts/main.gd` | MODIFY | Connect `$PoolEnvironment/BraceletOwner` and display state-appropriate surface lines via `DialogueReader`. |
| `tools/autotest.gd` | MODIFY | Capture `02_owner_hint` before diving and `06_owner_carrying` after resurfacing with the bracelet. |

---

## Codebase Contract

> Use these references exactly. If you need something that is not listed,
> check the code first and add it here.

### Exists

Verified on `main` at `b8bd0f4` (plus `TASK-006` additions):

```gdscript
# scenes/pool_environment.tscn:64-113
# PoolEnvironment (Node3D) → Pool (CSGCombiner3D):
#   Deck top at y = 0.3, Basin 12 × 4 × 25 (floor y = -3.5, north wall z = -12.5),
#   BoardStand at (0, 0.65, -13), DivingBoard at (0, 1.04, -11.6)

# scenes/title_screen.tscn:12-17 & scripts/title_screen.gd:28-33
# TitleScreen instances PoolEnvironment; TitleCamera orbits looking at Vector3(0, 0, -4.0)

# scripts/swimmer.gd:21-28 & scenes/swimmer.tscn:40-44
# Swimmer (CharacterBody3D, collision_layer = 2, collision_mask = 1, radius = 0.4)
func float_height() -> float: # -0.1
func is_at_surface() -> bool: # global_position.y >= float_height() - 0.05

# project.godot:34-36
# 3d_physics/layer_1 = "world", 3d_physics/layer_2 = "swimmer"

# Provided by TASK-006 in scripts/main.gd and scenes/main.tscn:
# enum State { LOOKING, CARRYING, RETURNED }
# HUD/DiscoveryLabel, HUD/PromptLabel, HUD/CarryingLabel
```

### Does not exist (do not reference)

- ~~`EncounterDialogue`, `DialogueReader`, `resources/dialogue/bracelet_owner.tres`~~ (created by this task)
- ~~`scenes/bracelet_owner.tscn`, `scripts/bracelet_owner.gd`~~ (created by this task)
- ~~`scenes/ui/encounter_complete.tscn`, `scripts/ui/encounter_complete.gd`~~ (created in `TASK-008`)
- ~~Third-party dialogue add-ons or external 3D character assets~~ (out of scope)

---

## Implementation notes

- Track `_swimmer_in_range: CharacterBody3D` from `TalkArea.body_entered`/`body_exited` and evaluate `var engaged := _swimmer_in_range != null and _swimmer_in_range.is_at_surface()` in `_physics_process`, emitting `swimmer_engaged_at_surface` / `swimmer_disengaged` only when `_engaged_at_surface` changes. This prevents both underwater triggers when swimming beneath her and missed triggers when rising straight to the surface inside `TalkArea`, while never re-firing every frame while floating beside her.
- Size and position `TalkArea` (for example around local `(0, -0.3, 0.4)` with radius `~2.4`) so a floating swimmer against the north wall (`z ≈ -12.1` near `x = -2.4`) enters easily, while center-lane dives under the diving board (`x = 0..0.3, z = -10.4`) stay outside her talk radius.
- On `TitleScreen`, `PoolEnvironment/BraceletOwner` has no `Swimmer` in the scene; ensure `bracelet_owner.gd` runs cleanly with zero errors and measure `TitleScreen` FPS on the Intel Iris 540.

---

## Acceptance criteria

- [x] On the live title screen, the primitive girl is visible from afar at the north edge of the pool near the diving board, rubbing her wrist.
- [x] Swimming up to her at the surface before picking up the bracelet displays *“It slipped off when I jumped in.”*; staying beside her does not flicker or repeat the line, and diving or swimming away clears it.
- [x] Passing underneath her underwater does not trigger any dialogue, while rising to the surface inside her range triggers the line for the current state.
- [x] Approaching her at the surface while carrying the bracelet displays *“Did you find my fish?”* read from `resources/dialogue/bracelet_owner.tres` (editable in the Godot Inspector), and blank lines in a resource emit a clear author warning without crashing.
- [x] `tools/autotest.gd` captures `02_owner_hint` and `06_owner_carrying` with passing assertions, and `godot --headless --path . --import` finishes without errors.
- [x] Playtest below passes on Ubuntu.

---

## Playtest on Ubuntu

1. Run `godot --headless --path . --import`.
2. Launch `godot --path .` and watch the title screen camera: confirm the girl is visible from afar by the diving board and record title FPS on the Intel Iris 540.
3. Press **Play**, swim at the surface to the girl, verify *“It slipped off when I jumped in.”*, wait several seconds beside her, then dive straight down under her and confirm her dialogue clears and stays hidden underwater.
4. Pick up the bracelet under the diving board, swim underwater beneath the girl, and rise straight up in front of her: confirm *“Did you find my fish?”* appears once you reach the surface.
5. Run `godot --path . --always-on-top -- --autotest --shots=<temporary-folder>` in a visible window, inspect `02_owner_hint.png` and `06_owner_carrying.png`, and record poolside FPS.

---

## Instructions for the implementer

1. Read the whole spec (`sdd/specs/return-the-bracelet.spec.md`).
2. Check that every task in `Depends-on` is in `sdd/tasks/completed/`.
3. Check the Codebase Contract against the code; update it before coding if something changed.
4. Set `Status: in-progress` and `Assigned-to`.
5. Create the branch `feat/TASK-007-meet-the-bracelet-owner` from `main`.
6. Implement only the scope. Record extra work as a new task.
7. Check the acceptance criteria and run the playtest.
8. Move this file to `sdd/tasks/completed/` and fill in the completion note.
9. Open a pull request to `main` with `Closes #13`.

---

## Completion note

**Completed by**: antigravity
**Date**: 2026-12-07
**Commits**: See branch `feat/TASK-007-meet-the-bracelet-owner` and its pull request, stacked on `feat/TASK-006-pick-up-the-bracelet` (`e4bdc84`).
**Playtest results**: Imported (`godot --headless --path . --import`) and launched cleanly in Godot 4.7.2 on Ubuntu Wayland (`Intel Iris Graphics 540`, 1280×720). Inspected rendered screenshots of the live title screen (`00_title_screen.png`, confirming the girl in her violet swimsuit is clearly visible from afar beside the diving board without any underwater glint) and the autotest run (`01_start_surface` through `06_owner_carrying`): `02_owner_hint.png` shows the girl rubbing her wrist at the pool's edge with *“It slipped off when I jumped in.”*, and `06_owner_carrying.png` shows *“Did you find my fish?”* alongside `"Carrying: Fish bracelet"`. A graphical edge-case probe verified that staying beside her for 1.5s emits `swimmer_engaged_at_surface` only once, diving beneath her clears her text, passing underneath her underwater never triggers dialogue, rising straight up inside `TalkArea` engages cleanly at the surface, and `DialogueReader.validate()` warns with the missing field name when a line is blank. Measured 63 FPS on the live title screen and 60 FPS poolside beside the girl on the Iris 540.
**Deviations from the spec**: none
