# Task: Add playable diving board, swim dash, beach ball, and garden dragonflies

**Task ID**: TASK-030
**Feature**: FEAT-016 ([`sdd/specs/diving-board-and-toys.spec.md`](../../specs/diving-board-and-toys.spec.md))
**Issue**: #60
**Status**: in-progress
**Assigned-to**: Antigravity
**Depends-on**: none

---

## Goal

Implement the playable diving board spring-and-dive arc, `sprint` swim dash (`Shift` / `LT`), interactive inflatable `BeachBall`, and fluttering garden dragonflies (`GardenLife`), fully localized EN/ES and verified in `tools/autotest.gd`.

## Acceptance criteria

- [ ] `Swimmer.start_diving_board_jump()` smoothly arcs off the north diving board and plunges into the pool with splash VFX & sound.
- [ ] `sprint` (`Shift` / `LT`) boosts swimming speed and stroke cadence cleanly.
- [ ] `BeachBall` floats, spins, hops gently on contact, and rebounds off basin walls.
- [ ] `GardenLife` flutters 4 lightweight dragonflies over the poolside hedges.
- [ ] `tools/autotest.gd` tests diving board jump and beach ball nudge cleanly.
