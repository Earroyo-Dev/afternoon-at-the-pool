# Task: Add Pool Journal and fourth swimmer with silver starfish charm

**Task ID**: TASK-027
**Feature**: FEAT-013 ([`sdd/specs/pool-journal-and-fourth-swimmer.spec.md`](../../specs/pool-journal-and-fourth-swimmer.spec.md))
**Issue**: #54
**Status**: completed (2026-12-14)
**Assigned-to**: Antigravity
**Depends-on**: none

---

## Goal

Add the fourth poolside encounter (`StarfishOwner` + `StarfishCharm` near the northeast ladder) and a cozy `JournalOverlay` accessible via `Tab` / Gamepad `Y` or from `PauseMenu`.

## Acceptance criteria

- [x] `StarfishCharm` (`starfish_charm`) glints on the pool floor at `(4.1, -3.5, -6.5)` and persists via `SaveGame`.
- [x] `StarfishOwner` waits along the northeast deck at `(6.35, 0.3, -4.6)` and celebrates holding the returned silver starfish charm.
- [x] `JournalOverlay` opens cleanly via `journal` (`Tab` / `Y`) or `PauseMenu` **Journal** button, listing all 4 swimmers' statuses and hints with zero layout clipping at 1280×720.
- [x] `tools/autotest.gd` completes all 4 encounters (`0 / 4` → `4 / 4`) and verifies `JournalOverlay`.

## Completion note

Added the fourth poolside swimmer (`StarfishOwner` in a straw sunhat by the northeast ladder), the 5-pointed metallic silver starfish charm (`StarfishCharm`), and the cozy `JournalOverlay` accessible via `Tab`/`Y` or `PauseMenu`. Verified visually across screenshots and full 4-encounter `--autotest` at 57 FPS on Intel Iris 540.
