# Task: Fix diving board physics/animation and align EN/ES swimmer dialogues

**Task ID**: TASK-033
**Feature**: FEAT-016 / FEAT-014 / FEAT-017 Playtest Polish
**Issue**: #66
**Status**: completed (2026-12-14)
**Assigned-to**: Antigravity
**Depends-on**: none

---

## Goal

Fix both issues spotted in the real Ubuntu playtest of `v0.6.0`:
1. Align every swimmer's dialogue and item naming in both English and Spanish (eliminating the west swimmer switching between "locker key" / "pulsera verde", the diving-board girl switching between "pececito" / "segura", the northeast swimmer switching between "dije" / "estrella de mar", and gender mismatches in the Pool Journal).
2. Rebuild the diving board climb and jump with realistic physics and upright standing posture on the board (smooth climb-out instead of teleporting, upright standing & walking with feet on top of the board, crouch & spring impulse, real gravity parabolic flight rotating into a headfirst dive, and smooth underwater drag deceleration).

## Acceptance criteria

- [x] All 5 swimmers' `.tres` dialogues, item descriptions, `JournalOverlay`, and `Locale.ES` translations use consistent object naming and grammatical gender.
- [x] Diving board climb/walk/crouch/spring/dive/plunge transitions smoothly with upright standing posture on the board and true gravity physics.
- [x] Visual screenshots of the standing-on-board walk, airborne dive, and water entry look grounded and natural.
- [x] Full 5-encounter `--autotest` passes cleanly on source and exported binary.

## Completion note

Aligned every swimmer's dialogue and item naming across all 5 `.tres` files, `LostItem` scenes, `JournalOverlay`, and `Locale.ES`, and rebuilt the diving board sequence with a smooth Bezier climb-out around the board, upright standing & walking posture on top of the board, flexing spring crouch, real gravity parabola aligned to velocity, and realistic underwater drag deceleration.
