# Feature Specification: Sunset epilogue dialogues and Pool Journal Summer Memories

**Feature ID**: FEAT-024
**Date**: 2026-12-14
**Author**: Emmanuel Arroyo
**Status**: approved
**GitHub**: Milestone #24 — *Sunset Epilogue & Summer Memories*
**Verified against**: commit b152704

---

## 1. Player experience

### Goals

- **Sunset epilogue dialogues.** Once all five treasures have been returned (during *Keep swimming* or after continuing a completed save), approaching any of the five swimmers shows a warm new golden-hour epilogue line reflecting on the sunset, glowing fairy lights, and poolside neighbors — fully localized in English and Spanish.
- **Summer Memories in Pool Journal (`Tab` / `Y`).** Add a clean two-tab bar (`Swimmers` / `Memories` — `Nadadores` / `Recuerdos`) inside `JournalOverlay` showcasing 7 cozy unlockable summer memories persisted in `SaveGame` (`[memories]` section):
  1. `deck_walk` — *Sunlit deck stroll* (climb out via a chrome pool ladder)
  2. `lounger_nap` — *Poolside lounger rest* (rest on any poolside lounger)
  3. `board_flip` — *Acrobatic dive* (perform a mid-air flip off the diving board)
  4. `duck_squeak` — *Rubber duck friend* (nudge the floating rubber duck)
  5. `hoop_goal` — *Beach ball goal* (score a goal in the floating hoop)
  6. `photo_snap` — *Sunset photographer* (capture a snapshot in Photo Mode)
  7. `all_returned` — *Every treasure found* (return all five lost treasures)
- Unlocking a new memory shows a gentle localized HUD toast (`"Memory unlocked: %s"` / `"Recuerdo desbloqueado: %s"`) without interrupting gameplay.

---

## 2. Design

| File | Action | Notes |
| --- | --- | --- |
| `scripts/save_game.gd` | MODIFY | Persist unlocked memory IDs under `[memories]` (`unlock_memory(id)`, `has_memory(id)`, `get_unlocked_memories()`) and clear them in `clear_save()`. |
| `scenes/ui/journal_overlay.tscn` & `scripts/ui/journal_overlay.gd` | MODIFY | Add `Swimmers` / `Memories` tab buttons, `show_memories_tab()` helper, and memory cards showing unlock badge + hint. |
| `scripts/ui/pause_menu.gd` | MODIFY | Emit `photo_saved` when `_capture_photo()` succeeds. |
| `scripts/swimmer.gd` | MODIFY | Emit `board_flipped`, `climbed_to_deck`, and `lounger_rested` signals so `main.gd` unlocks memories cleanly. |
| `scripts/main.gd` | MODIFY | Display warm epilogue lines when all 5 treasures are returned, connect memory triggers, and pass memory data to `JournalOverlay`. |
| `scripts/locale.gd` | MODIFY | Add Spanish translations for all 5 epilogue lines, tab labels, and all 7 memory titles & descriptions. |
| `tools/autotest.gd` | MODIFY | Verify memories unlock across the playthrough, verify `JournalOverlay` switches cleanly to the Memories tab, and verify sunset epilogue lines display once all 5 treasures are returned. |
