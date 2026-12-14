# Feature Specification: English / Spanish localization and text scaling

**Feature ID**: FEAT-014
**Date**: 2026-12-14
**Author**: Emmanuel Arroyo
**Status**: shipped (2026-12-14)
**GitHub**: Milestone #13 — *Localization & Accessibility*
**Verified against**: commit 8899f58

---

## 1. Player experience

### Problem

All menus, HUD labels, Pool Journal entries, item descriptions, and swimmer dialogues are hardcoded in English, and HUD dialogue/prompt text uses fixed font sizes with no scaling option for players who prefer larger or smaller subtitles.

### Goals

- **Live English / Spanish switcher.** Add a persisted `language` preference (`"en"` or `"es"`, default `"en"`) in `GameSettings` and a lightweight `Locale` autoload (`scripts/locale.gd`) translating all menus, HUD labels, Controls reference, Pool Journal, lost item text, and swimmer dialogues immediately when toggled.
- **HUD text size scaling.** Add a persisted `text_scale` preference (`0.85..1.35`, default `1.0`) in `GameSettings` scaling HUD dialogue, prompt, progress, carrying, and controls font sizes live.
- **Balanced Settings layout.** Add **Language** (`English` / `Español` toggle button) and **Text size** (`85%–135%` slider) to the right column of `SettingsMenu`, keeping both columns visually balanced inside 1280×720 with zero clipping in either language.

---

## 2. Design

| File | Action | Notes |
| --- | --- | --- |
| `scripts/game_settings.gd` | MODIFY | Add validated `language` (`"en"` / `"es"`) and `text_scale` (`0.85..1.35`) preferences persisted in `user://settings.cfg`. |
| `scripts/locale.gd`, `project.godot` | CREATE / MODIFY | Add `Locale` autoload providing `t(text: String) -> String` and `fmt(template: String, args: Array)` translating every UI, HUD, item, and dialogue string to Spanish when `GameSettings.language == "es"`. |
| `scenes/ui/settings_menu.tscn`, `scripts/ui/settings_menu.gd` | MODIFY | Add **Language** toggle button and **Text size** slider; localize all labels live on `GameSettings.changed`. |
| `scripts/title_screen.gd`, `scripts/main.gd`, `scripts/ui/pause_menu.gd`, `scripts/ui/journal_overlay.gd`, `scripts/ui/encounter_complete.gd` | MODIFY | Apply `Locale` translations live on `GameSettings.changed` and apply `GameSettings.text_scale` to HUD labels. |

---

## 3. Acceptance criteria

- [x] `GameSettings.language` (`"en"` / `"es"`) and `GameSettings.text_scale` (`0.85..1.35`) validate cleanly and persist in `user://settings.cfg`.
- [x] Switching between **English** and **Español** updates `TitleScreen`, `SettingsMenu`, `PauseMenu`, `ControlsOverlay`, `JournalOverlay`, `EncounterComplete`, HUD, item prompts, and all 4 swimmers' dialogues live with zero clipping at 1280×720.
- [x] Adjusting **Text size** scales HUD label font sizes live without overlapping or clipping.
- [x] Full 4-encounter `--autotest` passes in English and verifies live `Locale` Spanish translation and `text_scale` application without mutating user settings.
