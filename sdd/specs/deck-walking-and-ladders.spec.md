# Feature Specification: Playable pool ladders, deck walking, and lounger resting

**Feature ID**: FEAT-019
**Date**: 2026-12-14
**Author**: Emmanuel Arroyo
**Status**: approved
**GitHub**: Milestone #19 — *Deck Walking & Pool Ladders*
**Verified against**: commit 694510e

---

## 1. Player experience

### Problem

Players can only leave the water via the diving board jump sequence and cannot use the two chrome pool ladders, walk around the sunlit deck on foot, or relax on a poolside lounger to enjoy the afternoon view.

### Goals

- **Playable chrome ladders.** Approaching either chrome pool ladder (southwest `(-5.92, 5.8)` or northeast `(5.92, -6.5)`) at the surface shows a localized prompt (`Press E / X to climb out of the pool`); interacting climbs smoothly out onto the deck.
- **Upright deck walking & re-entry.** Walk and jog upright across the sunlit courtyard deck within the fence perimeter, chat with and return treasures to poolside swimmers on foot, climb onto the diving board from behind on foot, or walk/leap (`Space` / `A`) back into the pool from any edge with a splash burst.
- **Relaxing on poolside loungers.** Walk up to any open poolside lounger and press `E` / `X` (`Press E / X to rest on the lounger`) to recline peacefully looking out over the pool; press any movement input, `Space`, or `E` to stand right back up.

---

## 2. Design

| File | Action | Notes |
| --- | --- | --- |
| `scripts/swimmer.gd` | MODIFY | Add `Locomotion` state machine (`SWIMMING`, `LADDER_CLIMB`, `WALKING`, `LOUNGER_REST`, `JUMPING_IN`, `DIVING_BOARD`) with smooth transitions, upright stride animation, courtyard bounds, edge leap-in, and lounger recline. |
| `scripts/poolside_owner.gd` | MODIFY | Allow engagement both at the water surface and while walking upright on the deck (`is_walking_on_deck()`). |
| `scripts/main.gd` | MODIFY | Detect ladder climb-out spots, on-foot diving board approach, and lounger rest spots; display localized prompts and dispatch `Swimmer` actions cleanly. |
| `scripts/locale.gd` | MODIFY | Add Spanish translations for ladder climb-out, lounger rest, and stand-up prompts. |

---

## 3. Acceptance criteria

- [ ] Both chrome pool ladders smoothly climb the swimmer upright onto the deck with zero teleporting or surface audio leaks.
- [ ] On the deck, the swimmer walks/jogs upright, stays inside the courtyard fence, can talk to swimmers, can approach the diving board on foot, and leaps smoothly back into the pool from any edge with splash VFX.
- [ ] Resting on a poolside lounger reclines naturally facing the pool and stands back up cleanly on movement, `Space`, or `E`.
- [ ] Full 5-encounter `--autotest` verifies ladder climb-out, deck walking, lounger rest, and leaping back into the pool cleanly with zero warnings.
