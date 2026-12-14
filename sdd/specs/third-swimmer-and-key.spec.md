# Feature Specification: Third swimmer and lost locker key

**Feature ID**: FEAT-010
**Date**: 2026-12-14
**Author**: Emmanuel Arroyo
**Status**: shipped (2026-12-14)
**GitHub**: Milestone #9 — *Third Swimmer*
**Verified against**: commit a276451

---

## 1. Player experience

### Problem

The north and east edges of the pool each have a swimmer and lost treasure, leaving the west edge and southwest ladder area unpopulated. Adding a third swimmer sitting with legs dangling over the west edge looking for a lost brass locker key completes a cohesive trio of encounters around all three sunlit sides of the pool.

### Goals

- **A distinct seated poolside swimmer (`KeyOwner`).** Sitting on the west pool edge (`(-6.15, 0.3, -2.5)`) facing east into the pool in a sky-blue swimsuit and coral sun visor, gently kicking feet above the water while waiting, and holding up the green-coil brass key joyfully once returned.
- **A third distinct lost treasure (`brass_key`).** A gleaming golden brass locker key on a bright green wrist coil resting on the pool floor near the southwest metal ladder (`(-3.9, -3.5, 4.6)`), glinting visibly with positional `GlintAudio`.
- **Full 3-encounter progression and persistence.** `Returned: 0 / 3` → `1 / 3` → `2 / 3` → `3 / 3`, carrying up to all 3 items at once, silent restoration across any partial/full combination in `user://save.cfg`, and all 3 swimmers reflected on `TitleScreen`.

---

## 2. Design

| File | Action | Notes |
| --- | --- | --- |
| `resources/dialogue/key_owner.tres` | CREATE | Authored English `EncounterDialogue` for the west-edge seated swimmer. |
| `scenes/locker_key.tscn` | CREATE | Golden brass key + lime-green wrist coil using `LostItem` (`encounter_id = &"brass_key"`). |
| `scripts/key_owner.gd`, `scenes/key_owner.tscn` | CREATE | Seated west-edge swimmer extending `PoolsideOwner` with dangling kicking legs and held returned key. |
| `scenes/pool_environment.tscn`, `scenes/main.tscn` | MODIFY | Place `KeyOwner` at `(-6.15, 0.3, -2.5)` facing `+X`, `LockerKey` at `(-3.9, -3.5, 4.6)`, and widen `CarryingLabel` to `-560.0`. |
| `tools/autotest.gd` | MODIFY | Complete all 3 encounters (`red_goggles` → `brass_key` → `fish_bracelet`) and verify HUD + `SaveGame`. |

---

## 3. Acceptance criteria

- [x] `LockerKey` (`brass_key`) rests flush near the southwest ladder `(-3.9, -3.5, 4.6)` with glint and positional `GlintAudio`.
- [x] `KeyOwner` sits on the west deck edge `(-6.15, 0.3, -2.5)` kicking feet calmly, speaks authored `.tres` dialogue at the surface, and holds up the returned key happily.
- [x] All 3 encounters work in any order, persist cleanly to `user://save.cfg`, restore silently on **Continue**, and pass full 3-encounter `--autotest` at ~60 FPS on Intel Iris 540.
