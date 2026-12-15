# TASK-039: Add sunset epilogue dialogues and Summer Memories tab in Pool Journal

**Feature**: FEAT-024 (`sdd/specs/epilogue-and-memories.spec.md`)
**Issue**: #78
**Milestone**: #24 — *Sunset Epilogue & Summer Memories*
**Branch**: `feat/TASK-039-epilogue-and-memories`

## Acceptance Criteria

- [ ] All 5 swimmers display new localized EN/ES sunset epilogue dialogues once all 5 treasures are returned.
- [ ] `SaveGame` persists unlocked memory IDs under `[memories]` and resets them on `clear_save()`.
- [ ] `JournalOverlay` provides a clean `Swimmers` / `Memories` tab toggle showing all 7 memories with unlocked checkmarks and localized hints.
- [ ] Triggering ladder climb, lounger rest, diving board flip, rubber duck squeak, hoop goal, photo capture, and returning all 5 treasures unlocks the matching memory.
- [ ] `godot --headless --path . --import` and full `--autotest` pass with zero warnings or errors.
