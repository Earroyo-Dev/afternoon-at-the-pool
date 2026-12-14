# Feature Specification: Fifth mystery treasure and in-game Credits

**Feature ID**: FEAT-017
**Date**: 2026-12-14
**Author**: Emmanuel Arroyo
**Status**: shipped (2026-12-14)
**GitHub**: Milestone #16 — *Fifth Mystery & In-Game Credits*
**Verified against**: commit 07e573f

---

## 1. Player experience

### Problem

The southeast poolside deck by the sky-blue umbrella has no swimmer yet, none of the encounters cross-reference another swimmer across the pool, and players have no in-game Credits screen acknowledging the creator, engine, and CC0 audio contributors.

### Goals

- **Fifth poolside swimmer & painted seashell.** Add `ShellOwner` (`scenes/shell_owner.tscn`, `scripts/shell_owner.gd`, `resources/dialogue/shell_owner.tres`) at `(6.35, 0.3, 9.6)` by the southeast umbrella and `PaintedShell` (`scenes/painted_shell.tscn`, `painted_shell`) on the pool floor at `(-3.2, -3.5, 8.2)` beneath the floating coral pool ring, expanding the pool to 5 encounters (`Returned: 0 / 5` → `5 / 5`).
- **Cross-pool chained clue.** `ShellOwner` mentions asking the swimmer across the pool on the west edge, and `KeyOwner`'s follow-up line mentions spotting something turquoise sink right under the orange pool float.
- **In-game Credits overlay.** Add `CreditsOverlay` (`scenes/ui/credits_overlay.tscn`, `scripts/ui/credits_overlay.gd`), accessible from both `TitleScreen` (**Credits**) and the golden-hour `EncounterComplete` card (**Credits**), localized in English and Spanish.

---

## 2. Design

| File | Action | Notes |
| --- | --- | --- |
| `scenes/painted_shell.tscn` | CREATE | Scalloped turquoise-and-gold painted seashell (`LostItem`, `encounter_id = &"painted_shell"`). |
| `resources/dialogue/shell_owner.tres`, `resources/dialogue/key_owner.tres` | CREATE / MODIFY | Add fifth swimmer lines and cross-pool clue in `key_owner.tres`. |
| `scripts/shell_owner.gd`, `scenes/shell_owner.tscn` | CREATE | Fifth `PoolsideOwner` in a lavender dress & turquoise hairband by the southeast umbrella. |
| `scenes/ui/credits_overlay.tscn`, `scripts/ui/credits_overlay.gd` | CREATE | Clean EN/ES Credits card crediting Emmanuel Arroyo, Godot 4.7.2, omfgdude, Kenney, Félix Blume, Sara Lana, richardemoore, and tbsounddesigns. |
| `scenes/title_screen.tscn`, `scripts/title_screen.gd`, `scenes/ui/encounter_complete.tscn`, `scripts/ui/encounter_complete.gd` | MODIFY | Add **Credits** button wired to `CreditsOverlay` with clean focus restoration. |
| `scenes/pool_environment.tscn`, `scenes/main.tscn`, `scripts/main.gd`, `scripts/ui/journal_overlay.gd`, `scripts/locale.gd` | MODIFY | Register `ShellOwner` + `PaintedShell`, tighten 5-row Journal spacing to fit 1280×720 cleanly, and add all Spanish translations. |

---

## 3. Acceptance criteria

- [x] `PaintedShell` and `ShellOwner` integrate cleanly with `Main`, `SaveGame`, `PoolAtmosphere`, `JournalOverlay` (5 rows with zero clipping at 1280×720), and `Locale` (`Returned: 0 / 5` → `5 / 5`).
- [x] `CreditsOverlay` opens cleanly from both `TitleScreen` and `EncounterComplete`, renders with zero clipping in English and Spanish, and restores focus cleanly on close.
- [x] Full 5-encounter `--autotest` passes cleanly with zero errors or exit warnings.
