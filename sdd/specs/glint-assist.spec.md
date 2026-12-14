# Feature Specification: Optional Glint Assist setting

**Feature ID**: FEAT-018
**Date**: 2026-12-14
**Author**: Emmanuel Arroyo
**Status**: shipped (2026-12-14)
**GitHub**: Milestone #17 — *Glint Assist*
**Verified against**: commit 8cd4164

---

## 1. Player experience

### Problem

Players who want a maximally relaxed swim without scanning the pool floor closely have no accessibility option to make uncollected treasures easier to spot and hear from farther away.

### Goals

- **Persisted Glint Assist toggle.** Add `glint_assist: bool` (default `false`) to `GameSettings`, editable via a localized **Glint assist** (`Asistencia de destello`) `CheckButton` in `SettingsMenu` without overflowing 1280×720.
- **Live treasure visibility & audio boost.** Update `LostItem` (`scripts/lost_item.gd`) on `_ready()` and `GameSettings.changed`: when `glint_assist` is enabled, enlarge `$Glint` scale (`1.75x`), extend `$GlintLight.omni_range` (`2.0 → 3.6 m`) and peak twinkle brightness (`1.45x`), and expand `$GlintAudio.max_distance` (`9.0 → 18.0 m`).

---

## 2. Design

| File | Action | Notes |
| --- | --- | --- |
| `scripts/game_settings.gd` | MODIFY | Add validated `glint_assist: bool` (default `false`) persisted in `user://settings.cfg`. |
| `scripts/lost_item.gd` | MODIFY | Connect to `GameSettings.changed`, apply assist scaling to `$Glint`, `$GlintLight`, and `$GlintAudio`. |
| `scenes/ui/settings_menu.tscn`, `scripts/ui/settings_menu.gd`, `scripts/locale.gd` | MODIFY | Add localized **Glint assist** `CheckButton` cleanly inside `ControlsColumn` (keeping total panel height comfortably under 640 px at 1280×720). |

---

## 3. Acceptance criteria

- [x] `GameSettings.glint_assist` validates cleanly and persists in `user://settings.cfg`.
- [x] `LostItem` updates glint scale, light range, and glint audio range live when `glint_assist` toggles.
- [x] `SettingsMenu` renders cleanly with zero clipping at 1280×720 in both English and Spanish.
- [x] Full 5-encounter `--autotest` verifies `LostItem.apply_glint_assist(true)` and restoration cleanly.
