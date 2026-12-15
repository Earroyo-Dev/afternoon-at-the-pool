# Feature Specification: Living resort NPCs and beach & ocean quests

**Feature ID**: FEAT-030
**Date**: 2026-12-14
**Author**: Emmanuel Arroyo
**Status**: approved
**GitHub**: Milestone #30 — *Living Resort NPCs & Beach Quests*
**Verified against**: commit 3996f48

---

## 1. Player experience

### Goals

- **Three Living Resort Characters.** Outside the pool courtyard, the open resort comes alive with three friendly articulated characters featuring gentle breathing, head look-at toward the player, and bilingual EN/ES dialogue:
  1. **Mateo (Sunset Bar Bartender)** behind the Sunset Terrace Bar counter — misplaced his **Carved Coconut Cup** near the east Palm Cabanas.
  2. **Sofía (Cabana Guest)** relaxing by the middle Aqua Cabana — lost her **Pearl Anklet** while swimming over the coral reef east of the Sunset Pier.
  3. **Capitán Leo (Pier Fisherman)** near the tip of the Wooden Sunset Pier — a wave knocked his **Lucky Brass Compass** into the deep ocean water past the pier pilings.
- **Three Coastal & Ocean Quests.** Spot each glinting quest treasure on land or on the ocean reef floor, pick it up (`E` / `X`), return it to its owner on foot or from the water, and persist progress in `SaveGame` (`[resort_quests]`).
- **Resort Tab in Pool Journal (`Tab` / `Y`).** Add a third **`Resort`** tab to `JournalOverlay` summarizing the 3 resort quests (plus mini-game records and caught tropical fish as subsequent features land).

---

## 2. Design & Codebase Contract

| File | Action | Verified Contract |
| --- | --- | --- |
| `scripts/resort_npc.gd` | NEW | Articulated procedural resort character (skin, outfit, hat/visor, head look-at toward player, returned-item prop, EN/ES dialogue states). |
| `scripts/resort_quest_item.gd` | NEW | Glinting coastal/ocean quest treasure (`coconut_cup`, `pearl_anklet`, `brass_compass`) supporting `GameSettings.glint_assist` and clean save restoration. |
| `scripts/save_game.gd` | MODIFY | Add `[resort_quests]` section (`get_resort_quest_state`, `set_resort_quest_state`) preserving backward compatibility with `SAVE_VERSION = 1`. |
| `scenes/ui/journal_overlay.tscn` & `scripts/ui/journal_overlay.gd` | MODIFY | Add `ResortTabButton` (`Swimmers` / `Resort` / `Memories`) rendering resort quests and activity stats. |
| `scripts/resort_world.gd`, `scripts/main.gd`, `scripts/locale.gd` | MODIFY | Spawn the 3 resort NPCs & 3 quest items, wire HUD discovery/handover prompts, award completion memory `resort_helper`, and localize all strings in EN/ES. |
| `tools/autotest.gd` | MODIFY | Verify talking to Mateo, Sofía, and Capitán Leo, recovering and returning their items (including diving to the ocean reef), and inspecting the `Resort` Journal tab. |
