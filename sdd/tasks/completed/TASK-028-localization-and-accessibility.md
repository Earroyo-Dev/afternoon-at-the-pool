# Task: Add English / Spanish localization and HUD text scaling

**Task ID**: TASK-028
**Feature**: FEAT-014 ([`sdd/specs/localization-and-accessibility.spec.md`](../../specs/localization-and-accessibility.spec.md))
**Issue**: #56
**Status**: completed (2026-12-14)
**Assigned-to**: Antigravity
**Depends-on**: none

---

## Goal

Add live **English / Español** localization across all menus, HUD, Pool Journal, lost items, and swimmer dialogues plus a persisted HUD **Text size** slider (`85%–135%`) in `SettingsMenu`.

## Acceptance criteria

- [x] `GameSettings` persists validated `language` (`"en"` / `"es"`) and `text_scale` (`0.85..1.35`).
- [x] `Locale` autoload translates all UI, HUD, item, and dialogue strings cleanly when `language == "es"` and defaults cleanly to English.
- [x] `SettingsMenu` renders both English and Spanish layouts with zero clipping at 1280×720 (screenshots inspected).
- [x] `tools/autotest.gd` completes all 4 encounters and verifies `Locale` ES/EN switching and `text_scale` HUD scaling.

## Completion note

Added `Locale` autoload (`scripts/locale.gd`), persisted `language` (`"en"`/`"es"`) and `text_scale` (`0.85..1.35`) in `GameSettings`, balanced two-column `SettingsMenu` with **Language** toggle and **Text size** slider (`760×578` centered at `(260, 71)` in both languages), and live localization across all menus, Pool Journal, HUD, lost items, and swimmer dialogues. Verified visually and via full 4-encounter `--autotest`.
