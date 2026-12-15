# TASK-045: Add living resort NPCs (bartender, cabana guest, pier fisherman) and 3 beach & ocean quests

**Feature**: FEAT-030 (`sdd/specs/living-resort-npcs.spec.md`)
**Issue**: #89
**Milestone**: #30 — *Living Resort NPCs & Beach Quests*
**Branch**: `feat/TASK-045-living-resort-npcs`

## Acceptance Criteria

- [x] Three articulated resort NPCs (Mateo at Sunset Terrace Bar, Sofía at Palm Cabanas, Capitán Leo on Sunset Pier) breathe, look toward the player, and speak localized EN/ES dialogue.
- [x] Three glinting resort & ocean quest items (Carved Coconut Cup, Pearl Anklet on the coral reef, Lucky Brass Compass off the pier) can be found, carried, returned, and persisted in `SaveGame`.
- [x] `JournalOverlay` adds a `Resort` tab summarizing the 3 resort quests and resort activity stats.
- [x] `godot --headless --path . --import` and full `--autotest` pass with zero warnings or errors.
