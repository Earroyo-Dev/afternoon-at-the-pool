# TASK-020: Generalize lost-item and poolside-owner encounter loop

**Feature**: FEAT-007 — Second lost item and swimmer
**Spec**: `sdd/specs/second-swimmer-and-goggles.spec.md`
**Issue**: #40
**Status**: done
**Priority**: high
**Effort**: M (2–4h)
**Depends-on**: none
**Assigned-to**: antigravity

---

## Context

Implements Module 1 of `FEAT-007` (`sdd/specs/second-swimmer-and-goggles.spec.md`). Extracts reusable `LostItem` and `PoolsideOwner` base classes and generalizes `Main`, `TitleScreen`, `EncounterComplete`, and HUD (`ProgressLabel` + multi-item `CarryingLabel`) so the pool supports any number of lost treasures and poolside swimmers in any completion order, while preserving 100% compatibility with the existing `fish_bracelet` encounter.

---

## Scope

- Create `scripts/lost_item.gd` (`class_name LostItem`) managing `encounter_id`, `item_name`, `description`, `handover_prompt`, glint light twinkle, `GlintAudio`, `InspectArea`, `is_collected()`, `collect()`, `restore_collected()`, and `stop_cues()`. Update `scripts/bracelet.gd` to extend `LostItem` with `fish_bracelet` defaults.
- Create `scripts/poolside_owner.gd` (`class_name PoolsideOwner`) managing `encounter_id`, `dialogue: EncounterDialogue`, `TalkArea` surface engagement, `is_swimmer_engaged_at_surface()`, `has_item_returned()`, `show_item_returned()`, `restore_returned()`, and virtual pose hooks. Update `scripts/bracelet_owner.gd` to extend `PoolsideOwner` (keeping `has_bracelet_returned()` and `show_bracelet_returned()` aliases).
- Update `scenes/main.tscn` to add `HUD/ProgressLabel` (top-left, hidden when only 1 encounter exists or showing `"Returned: X / N"` when `N > 1`) and widen `HUD/CarryingLabel` (`offset_left = -480.0`) so multi-item carrying strings fit cleanly on one line.
- Update `scripts/ui/encounter_complete.gd` to support setting custom heading/summary text via `configure(heading_text: String, summary_text: String) -> void` while preserving the existing default text for 1 encounter.
- Update `scripts/main.gd` to discover all `LostItem` and `PoolsideOwner` encounters by `encounter_id`, track per-encounter `State`, allow carrying multiple items simultaneously, autosave each encounter independently to `SaveGame`, restore every encounter silently on `CONTINUE`, stop every item's `GlintAudio` on quit, and trigger `EncounterComplete` only when all encounters are `RETURNED`.
- Update `scripts/title_screen.gd` to restore every `PoolsideOwner` child under `PoolEnvironment` whose `SaveGame.get_encounter_state(owner.encounter_id) == "returned"`.

**Out of scope:**

- Creating the red goggles treasure and second poolside swimmer (belongs to `TASK-021`).

---

## Files

| File | Action | Description |
| --- | --- | --- |
| `scripts/lost_item.gd` | CREATE | Reusable `LostItem` base class for floor treasures. |
| `scripts/bracelet.gd` | MODIFY | Extend `LostItem` with `fish_bracelet` defaults. |
| `scripts/poolside_owner.gd` | CREATE | Reusable `PoolsideOwner` base class for poolside NPCs. |
| `scripts/bracelet_owner.gd` | MODIFY | Extend `PoolsideOwner` preserving wrist-rubbing/happy animations and compatibility aliases. |
| `scenes/main.tscn` | MODIFY | Add `HUD/ProgressLabel` and widen `HUD/CarryingLabel`. |
| `scripts/ui/encounter_complete.gd` | MODIFY | Add `configure(heading_text, summary_text)` helper. |
| `scripts/main.gd` | MODIFY | Multi-encounter tracking, HUD formatting, save/restore, and final-return completion. |
| `scripts/title_screen.gd` | MODIFY | Restore returned visuals for all `PoolsideOwner` children under `PoolEnvironment`. |

---

## Codebase Contract

### Exists (verified at commit 61da93c)

```gdscript
# scripts/bracelet.gd:1-57
# scripts/bracelet_owner.gd:1-99
# scripts/main.gd:1-203
# scripts/title_screen.gd:1-96
# scripts/ui/encounter_complete.gd:1-28
# scenes/main.tscn:95-115
```

### Does not exist (do not reference)

- ~~`scripts/lost_item.gd` or `scripts/poolside_owner.gd`~~: created by this task.
- ~~`scenes/goggles.tscn` or `scenes/goggles_owner.tscn`~~: created by `TASK-021`.

---

## Acceptance criteria

- [x] `LostItem` and `PoolsideOwner` cleanly factor out shared treasure and NPC behavior with zero regressions to `Bracelet` or `BraceletOwner`.
- [x] `Main` manages an arbitrary list of encounters keyed by `encounter_id`, supports carrying multiple items, persists/restores each encounter via `SaveGame`, and triggers `EncounterComplete` when all encounters reach `RETURNED`.
- [x] `TitleScreen` restores every `PoolsideOwner` whose encounter is saved as `"returned"`.
- [x] `godot --headless --path . --import` and existing graphical `--autotest` pass on Ubuntu at ~60 FPS on Intel Iris 540 with zero exit warnings.

---

## Playtest on Ubuntu

1. Run `godot --headless --path . --import` and confirm zero errors.
2. Run `godot --path . --always-on-top -- --autotest --shots=<temp-folder>` and confirm the existing full fish-bracelet encounter passes cleanly at ~60 FPS with zero warnings.

---

## Completion note

**Completed by**: antigravity
**Date**: 2026-12-14
**Commits**: see PR for `feat/TASK-020-generalize-pool-encounters`
**Playtest results**:
- `godot --headless --path . --import` registered `LostItem` and `PoolsideOwner` globally with exit code `0` and zero errors.
- Graphical `--autotest` on Ubuntu (`Vulkan 1.4 Forward+`, Intel Iris 540) completed the full fish bracelet encounter at **60 FPS** with zero regressions and zero exit warnings.
**Deviations from the spec**: none.
