# TASK-021: Add red swimming goggles, east-edge swimmer, and 2-encounter verification

**Feature**: FEAT-007 — Second lost item and swimmer
**Spec**: `sdd/specs/second-swimmer-and-goggles.spec.md`
**Issue**: #41
**Status**: done
**Priority**: high
**Effort**: M (2–4h)
**Depends-on**: TASK-020
**Assigned-to**: antigravity

---

## Context

Implements Module 2 of `FEAT-007` (`sdd/specs/second-swimmer-and-goggles.spec.md`). Builds the second lost treasure (**Red swimming goggles**) and second poolside swimmer (**Goggles owner** on the east deck), wires them into `PoolEnvironment` and `Main`, extends `tools/autotest.gd` to complete both encounters in one swim, verifies partial and full save/reload across source and exported Linux binary, and updates `README.md`.

---

## Scope

- Create `scenes/goggles.tscn` using `LostItem` (`encounter_id = &"red_goggles"`, `item_name = "Red goggles"`, `description = "A pair of bright red swimming goggles."`, `handover_prompt = "Press E / X to give the goggles"`), coral-red twin-lens goggle mesh with cyan lenses & white strap, `Glint`, `GlintLight`, `GlintAudio`, and `InspectArea`.
- Create `resources/dialogue/goggles_owner.tres` (`EncounterDialogue`) with authored English lines for hint, carrying, handover, and after-return states.
- Create `scripts/goggles_owner.gd` (extending `PoolsideOwner`) and `scenes/goggles_owner.tscn`: distinct stylized swimmer in teal trunks and yellow shirt shading his eyes while searching the east lane, then wearing the red goggles on his forehead happily once returned.
- Place `GogglesOwner` in `scenes/pool_environment.tscn` at `(6.35, 0.3, 3.2)` rotated `-90°` around Y (facing west into the pool), and `Goggles` in `scenes/main.tscn` at `(3.8, -3.5, 1.8)`.
- Extend `tools/autotest.gd` to complete both encounters (`red_goggles` then `fish_bracelet`), asserting `Returned: 0 / 2` → `1 / 2` (no premature completion card) → `2 / 2` (opens `"All treasures returned"`), plus `SaveGame` persistence for both encounter IDs.
- Verify multi-encounter save/reload (carrying both items, partial `1 / 2` restore, full `2 / 2` restore, and **New swim** reset) via a dedicated graphical probe and verify both source and exported Linux binary `--autotest` on Intel Iris 540.
- Update `README.md` with both lost treasures, both swimmers, and Milestone #6 (*More Swimmers*).

**Out of scope:**

- Third-party 3D models or audio downloads.

---

## Files

| File | Action | Description |
| --- | --- | --- |
| `scenes/goggles.tscn` | CREATE | Coral-red swimming goggles lost item scene with glint and positional audio. |
| `resources/dialogue/goggles_owner.tres` | CREATE | Authored English `EncounterDialogue` for the east-edge swimmer. |
| `scripts/goggles_owner.gd` | CREATE | Second swimmer animation script extending `PoolsideOwner`. |
| `scenes/goggles_owner.tscn` | CREATE | Second swimmer scene with eye-shading search pose and forehead goggles prop. |
| `scenes/pool_environment.tscn` | MODIFY | Add `GogglesOwner` on the east deck at `(6.35, 0.3, 3.2)`. |
| `scenes/main.tscn` | MODIFY | Add `Goggles` on the east pool floor at `(3.8, -3.5, 1.8)`. |
| `tools/autotest.gd` | MODIFY | Complete both encounters in one swim and assert HUD + `SaveGame` persistence. |
| `README.md` | MODIFY | Document both treasures, both swimmers, and Milestone #6 (*More Swimmers*). |

---

## Codebase Contract

### Exists (verified at commit 61da93c, plus TASK-020 outputs)

```gdscript
# scripts/lost_item.gd (TASK-020): LostItem base class
# scripts/poolside_owner.gd (TASK-020): PoolsideOwner base class
# scenes/pool_environment.tscn:82-120 (Deck y=0.3, Basin floor y=-3.5, east wall x=6.0)
# scenes/main.tscn:18-134 (HUD/ProgressLabel, HUD/CarryingLabel, HUD/EncounterComplete)
# shaders/glint.gdshader, assets/audio/glint_twinkle.wav
```

### Does not exist (do not reference)

- ~~`scenes/goggles.tscn`, `scenes/goggles_owner.tscn`, `scripts/goggles_owner.gd`, `resources/dialogue/goggles_owner.tres`~~: created by this task.

---

## Acceptance criteria

- [x] Red swimming goggles sit flush on the east pool floor `(3.8, -3.5, 1.8)` with visible glint and positional `GlintAudio`.
- [x] East-edge swimmer stands at `(6.35, 0.3, 3.2)` facing the pool, shades his eyes while waiting, engages at the surface with valid `.tres` dialogue, and wears the red goggles on his forehead happily once returned.
- [x] Both encounters can be completed in any order (including carrying both items at once); `ProgressLabel` updates `0 / 2` → `1 / 2` → `2 / 2`; `EncounterComplete` opens with `"All treasures returned"` only after the final handover.
- [x] Partial (`1 / 2`) and full (`2 / 2`) saves restore silently on **Continue** at `(0, -0.1, 9)`, `TitleScreen` reflects both returned owners, and **New swim** resets both cleanly while preserving `user://settings.cfg`.
- [x] `godot --headless --path . --import`, graphical multi-encounter save probe, source `--autotest`, and exported Linux binary `--autotest` all pass at ~60 FPS on Intel Iris 540 with zero warnings.
- [x] `README.md` documents both treasures, both swimmers, and Milestone #6 (*More Swimmers*).

---

## Playtest on Ubuntu

1. Run `godot --headless --path . --import` and confirm zero errors or dialogue warnings.
2. Run graphical probe capturing screenshots of `GogglesOwner` (waiting & returned), `Goggles` underwater, multi-item `CarryingLabel`, partial `1 / 2` restore, and `TitleScreen` with both swimmers returned.
3. Run full 2-encounter `--autotest` from source and exported Linux binary `build/linux/afternoon-at-the-pool.x86_64`, inspecting screenshots and recording FPS on Intel Iris 540.

---

## Completion note

**Completed by**: antigravity
**Date**: 2026-12-14
**Commits**: see PR for `feat/TASK-021-add-red-goggles-and-owner`
**Playtest results**:
- `godot --headless --path . --import` exited `0` with zero errors or dialogue validation warnings.
- Graphical multi-encounter save probe (`Vulkan 1.4 Forward+`, Intel Iris 540, **60 FPS**, screenshots inspected) verified dual-item carrying (`"Carrying: Fish bracelet, Red goggles"`), partial `1 / 2` restore, full `2 / 2` restore (both owners reflected on `TitleScreen` and in `Main` without reopening `EncounterComplete`), and **New swim** full reset.
- Full 2-encounter `--autotest` passed at **60 FPS** from both source and exported Linux binary (`build/linux/afternoon-at-the-pool.x86_64`), completing `red_goggles` (`Returned: 1 / 2`, no premature completion card) then `fish_bracelet` (`Returned: 2 / 2`, `"All treasures returned"` card, `pickup=2 return=2 complete=1`, `strokes=26 dive=2 bubbles=2 resurface=2`), zero exit warnings, no leftover autotest save file, and screenshots visually inspected (`02_goggles_owner_hint.png`, `03_at_goggles.png`, `05_goggles_returned.png`, `09_all_treasures_returned.png`).
**Deviations from the spec**: none.
