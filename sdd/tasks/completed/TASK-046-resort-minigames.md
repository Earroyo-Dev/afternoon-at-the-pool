# TASK-046: Add scooter checkpoint race, beach soccer scoreboard, and relaxed pier fishing

**Feature**: FEAT-031 (`sdd/specs/resort-minigames.spec.md`)
**Issue**: #90
**Milestone**: #31 — *Resort Mini-Games & Saved Records*
**Branch**: `feat/TASK-046-resort-minigames`

## Acceptance Criteria

- [x] Scooter Time Trial runs a 6-checkpoint glowing ring circuit around the resort with live timer and persisted best time.
- [x] Beach Soccer displays a 3D scoreboard beside the goal and persists career/best goals.
- [x] Pier Fishing lets players cast off the Sunset Pier, wait for a bite, and reel in 5 collectible tropical fish species persisted in `SaveGame` and shown in the `Resort` Journal tab.
- [x] `godot --headless --path . --import` and full `--autotest` pass with zero warnings or errors.
