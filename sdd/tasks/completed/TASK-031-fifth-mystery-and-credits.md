# Task: Add fifth mystery treasure (painted seashell) and in-game Credits

**Task ID**: TASK-031
**Feature**: FEAT-017 ([`sdd/specs/fifth-mystery-and-credits.spec.md`](../../specs/fifth-mystery-and-credits.spec.md))
**Issue**: #62
**Status**: completed (2026-12-14)
**Assigned-to**: Antigravity
**Depends-on**: none

---

## Goal

Add the fifth poolside encounter (`ShellOwner` + `PaintedShell` with cross-pool clue from `KeyOwner`), adjust the 5-row `JournalOverlay` layout to fit cleanly at 1280×720, and build the localized `CreditsOverlay` accessible from `TitleScreen` and `EncounterComplete`.

## Acceptance criteria

- [x] `PaintedShell` (`painted_shell`) glints at `(-3.2, -3.5, 8.2)` and persists cleanly via `SaveGame`.
- [x] `ShellOwner` waits at `(6.35, 0.3, 9.6)` and celebrates holding her painted seashell.
- [x] `JournalOverlay` renders all 5 entries cleanly with zero clipping at 1280×720.
- [x] `CreditsOverlay` opens from `TitleScreen` and `EncounterComplete`, localizes EN/ES, and closes cleanly.
- [x] `tools/autotest.gd` completes all 5 encounters (`0 / 5` → `5 / 5`) and verifies `CreditsOverlay`.

## Completion note

Added the fifth poolside swimmer (`ShellOwner` by the southeast umbrella), the hand-painted turquoise-and-gold seashell (`PaintedShell`) with a cross-pool clue echoed by `KeyOwner`, tightened the 5-row `JournalOverlay` layout to fit spaciously at 1280×720, and added the localized `CreditsOverlay` accessible from `TitleScreen` and `EncounterComplete`. Verified visually and via full 5-encounter `--autotest`.
