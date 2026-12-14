# Task: Add playable diving board, swim dash, beach ball, and garden dragonflies

**Task ID**: TASK-030
**Feature**: FEAT-016 ([`sdd/specs/diving-board-and-toys.spec.md`](../../specs/diving-board-and-toys.spec.md))
**Issue**: #60
**Status**: completed (2026-12-14)
**Assigned-to**: Antigravity
**Depends-on**: none

---

## Goal

Implement the playable diving board spring-and-dive arc, `sprint` swim dash (`Shift` / `LT`), interactive inflatable `BeachBall`, and fluttering garden dragonflies (`GardenLife`), fully localized EN/ES and verified in `tools/autotest.gd`.

## Acceptance criteria

- [x] `Swimmer.start_diving_board_jump()` smoothly arcs off the north diving board and plunges into the pool with splash VFX & sound.
- [x] `sprint` (`Shift` / `LT`) boosts swimming speed and stroke cadence cleanly.
- [x] `BeachBall` floats, spins, hops gently on contact, and rebounds off basin walls.
- [x] `GardenLife` flutters 4 lightweight dragonflies over the poolside hedges.
- [x] `tools/autotest.gd` tests diving board jump and beach ball nudge cleanly.

## Completion note

Implemented playable north diving board (`DivingBoardZone` + `Swimmer.start_diving_board_jump()` + amplified splash VFX), `sprint` swim dash (`Shift`/`LT`), interactive spinning/hopping `BeachBall` (`scripts/beach_ball.gd`), and 4 fluttering garden dragonflies (`scripts/garden_life.gd`), all localized EN/ES and verified visually and via `--autotest`.
