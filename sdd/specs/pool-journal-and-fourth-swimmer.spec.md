# Feature Specification: Pool Journal and fourth swimmer

**Feature ID**: FEAT-013
**Date**: 2026-12-14
**Author**: Emmanuel Arroyo
**Status**: shipped (2026-12-14)
**GitHub**: Milestone #12 — *Pool Journal & Fourth Swimmer*
**Verified against**: commit 66ef679

---

## 1. Player experience

### Problem

With three swimmers already around the pool and a fourth planned, players have no quick way to review who they have met, what each swimmer lost, or which treasures remain without swimming back to every deck edge. Meanwhile, the northeast ladder area has no lost treasure or poolside swimmer yet.

### Goals

- **Fourth swimmer & silver starfish charm.** Add `StarfishOwner` (`scenes/starfish_owner.tscn`, `scripts/starfish_owner.gd`, `resources/dialogue/starfish_owner.tres`) on the northeast deck edge `(6.35, 0.3, -4.6)` and `StarfishCharm` (`scenes/starfish_charm.tscn`, `starfish_charm`) glinting on the pool floor near the northeast ladder `(4.1, -3.5, -6.5)`, expanding the pool to 4 encounters (`Returned: 0 / 4` → `4 / 4`).
- **Cozy Pool Journal.** Add `JournalOverlay` (`scenes/ui/journal_overlay.tscn`, `scripts/ui/journal_overlay.gd`) accessible anytime via **`Tab` / Gamepad `Y`** (`journal` action) or from the **Journal** button in `PauseMenu`, showing each swimmer's location label, live status (**Not met yet** / **Looking** / **Carrying** / **Returned**), and hint line once met.

---

## 2. Design

| File | Action | Notes |
| --- | --- | --- |
| `scenes/starfish_charm.tscn` | CREATE | 5-pointed metallic silver starfish charm + chain ring (`LostItem`, `encounter_id = &"starfish_charm"`). |
| `resources/dialogue/starfish_owner.tres` | CREATE | `EncounterDialogue` lines for the northeast deck swimmer. |
| `scripts/starfish_owner.gd`, `scenes/starfish_owner.tscn` | CREATE | `PoolsideOwner` subclass standing at `(6.35, 0.3, -4.6)` glancing toward the northeast ladder, celebrating with the returned starfish charm. |
| `scenes/pool_environment.tscn`, `scenes/main.tscn` | MODIFY | Place `StarfishOwner` and `StarfishCharm`; add `Tab / Y: journal` hint to `ControlsLabel`. |
| `scripts/input_actions.gd` | MODIFY | Register `journal` action (`KEY_TAB`, `JOY_BUTTON_Y`). |
| `scenes/ui/journal_overlay.tscn`, `scripts/ui/journal_overlay.gd` | CREATE | Clean 4-entry Pool Journal card fitting spaciously inside 1280×720. |
| `scenes/ui/pause_menu.tscn`, `scripts/ui/pause_menu.gd`, `scripts/main.gd` | MODIFY | Track `met` per encounter, expose `get_journal_entries()`, add **Journal** button and `Tab`/`Y` shortcut, and list `Journal` in `ControlsOverlay`. |

---

## 3. Acceptance criteria

- [x] `StarfishCharm` and `StarfishOwner` integrate cleanly into `Main`, `SaveGame`, `PoolAtmosphere`, and `EncounterComplete` (`Returned: 0 / 4` → `4 / 4`).
- [x] `JournalOverlay` opens via `Tab` / Gamepad `Y` during play or via **Journal** in `PauseMenu`, displays accurate live status and hints for all 4 swimmers with zero clipping at 1280×720, and closes cleanly back to play or Pause.
- [x] `godot --headless --path . --import` and full 4-encounter `--autotest` (including Journal open/verify/close) pass cleanly with zero warnings.
