# Task: Add Pool Journal and fourth swimmer with silver starfish charm

**Task ID**: TASK-027
**Feature**: FEAT-013 ([`sdd/specs/pool-journal-and-fourth-swimmer.spec.md`](../../specs/pool-journal-and-fourth-swimmer.spec.md))
**Issue**: #54
**Status**: in-progress
**Assigned-to**: Antigravity
**Depends-on**: none

---

## Goal

Add the fourth poolside encounter (`StarfishOwner` + `StarfishCharm` near the northeast ladder) and a cozy `JournalOverlay` accessible via `Tab` / Gamepad `Y` or from `PauseMenu`.

## Acceptance criteria

- [ ] `StarfishCharm` (`starfish_charm`) glints on the pool floor at `(4.1, -3.5, -6.5)` and persists via `SaveGame`.
- [ ] `StarfishOwner` waits along the northeast deck at `(6.35, 0.3, -4.6)` and celebrates holding the returned silver starfish charm.
- [ ] `JournalOverlay` opens cleanly via `journal` (`Tab` / `Y`) or `PauseMenu` **Journal** button, listing all 4 swimmers' statuses and hints with zero layout clipping at 1280×720.
- [ ] `tools/autotest.gd` completes all 4 encounters (`0 / 4` → `4 / 4`) and verifies `JournalOverlay`.
