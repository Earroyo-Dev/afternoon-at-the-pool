# Task: Add playable pool ladders, upright deck walking, and lounger resting

**Task ID**: TASK-034
**Feature**: FEAT-019 ([`sdd/specs/deck-walking-and-ladders.spec.md`](../../specs/deck-walking-and-ladders.spec.md))
**Issue**: #68
**Status**: in-progress
**Assigned-to**: Antigravity
**Depends-on**: none

---

## Goal

Extend `Swimmer`, `PoolsideOwner`, `Main`, and `Locale` so players can climb out via either chrome pool ladder, walk upright across the sunlit courtyard deck, rest on poolside loungers, and leap back into the water from any edge.

## Acceptance criteria

- [ ] Both ladders climb smoothly out onto the deck into upright `WALKING` mode.
- [ ] Deck walking supports `WASD`/stick + `Shift`/`LT` jog, courtyard bounds, talking to swimmers, entering the diving board from behind, and leaping cleanly back into the pool.
- [ ] Lounger resting reclines naturally facing the pool and stands back up cleanly.
- [ ] `tools/autotest.gd` exercises ladder climb-out, deck walk, lounger rest, and pool leap-in cleanly.
